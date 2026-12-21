import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:cryptography/cryptography.dart';
import 'package:hashlib/hashlib.dart' as hl;

/// Cryptographic utilities used across the Bio-Vote server and protocol.
final class EvmCrypto {
  EvmCrypto._();

  static final _csprng = Random.secure();
  static final _aesGcm = AesGcm.with256bits();
  static final _aesCbcRaw = AesCbc.with256bits(
    macAlgorithm: MacAlgorithm.empty,
  );
  static final _hmacSha256 = Hmac.sha256();
  static final _sha256 = Sha256();

  /// Generates [length] cryptographically secure random bytes.
  static Uint8List randomBytes(int length) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _csprng.nextInt(256);
    }
    return out;
  }

  /// Generates a URL-safe random token with [byteCount] bytes of entropy.
  static String randomToken({int byteCount = 32}) =>
      base64UrlEncode(randomBytes(byteCount)).replaceAll('=', '');

  /// Encodes raw [bytes] as lowercase hexadecimal.
  static String bytesToHex(List<int> bytes) => hex.encode(bytes);

  /// Decodes a hexadecimal [input] string into raw bytes.
  static Uint8List hexToBytes(String input) {
    final clean = input.trim();
    if (clean.length.isOdd) {
      throw const FormatException('Hex string must have an even length');
    }
    return Uint8List.fromList(hex.decode(clean));
  }

  /// Constant-time comparison of two equal-or-unequal byte sequences.
  static bool constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// Computes the SHA-256 digest of [data].
  static Future<Uint8List> sha256(List<int> data) async {
    final hash = await _sha256.hash(data);
    return Uint8List.fromList(hash.bytes);
  }

  /// Computes the lowercase hex-encoded SHA-256 digest of [data].
  static Future<String> sha256Hex(List<int> data) async =>
      bytesToHex(await sha256(data));

  /// Computes HMAC-SHA256 over [message] using [key].
  static Future<Uint8List> hmacSha256(List<int> key, List<int> message) async {
    final mac = await _hmacSha256.calculateMac(
      message,
      secretKey: SecretKey(key),
    );
    return Uint8List.fromList(mac.bytes);
  }

  /// Computes lowercase hex-encoded HMAC-SHA256 over [message] using [key].
  static Future<String> hmacSha256Hex(List<int> key, List<int> message) async =>
      bytesToHex(await hmacSha256(key, message));

  /// RFC 5869 HKDF-SHA256 key derivation.
  static Future<Uint8List> hkdfSha256({
    required List<int> ikm,
    List<int> salt = const [],
    List<int> info = const [],
    int length = 32,
  }) async {
    final kdf = Hkdf(hmac: _hmacSha256, outputLength: length);
    final derived = await kdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: salt,
      info: info,
    );
    return Uint8List.fromList(await derived.extractBytes());
  }

  /// Encrypt-then-MAC using AES-256-CBC (PKCS#7) + HMAC-SHA256 over
  /// `aad || iv || ciphertext`.
  ///
  /// Matches the ESP32-S3 Toit firmware cipher suite byte-for-byte.
  static Future<({Uint8List iv, Uint8List ciphertext, Uint8List mac})>
  encryptCbcHmac({
    required List<int> encKey,
    required List<int> macKey,
    required List<int> plaintext,
    required List<int> aad,
    Uint8List? iv,
  }) async {
    if (encKey.length != 32 || macKey.length != 32) {
      throw ArgumentError('AES-256-CBC + HMAC-SHA256 requires 32-byte keys');
    }
    final nonce = iv ?? randomBytes(16);
    if (nonce.length != 16) {
      throw ArgumentError('AES-CBC IV must be 16 bytes');
    }
    final box = await _aesCbcRaw.encrypt(
      plaintext,
      secretKey: SecretKey(encKey),
      nonce: nonce,
    );
    final ct = Uint8List.fromList(box.cipherText);
    final macInput = Uint8List(aad.length + nonce.length + ct.length)
      ..setAll(0, aad)
      ..setAll(aad.length, nonce)
      ..setAll(aad.length + nonce.length, ct);
    final mac = await hmacSha256(macKey, macInput);
    return (iv: nonce, ciphertext: ct, mac: mac);
  }

  /// Verifies HMAC-SHA256 in constant time BEFORE decrypting AES-256-CBC.
  static Future<Uint8List> decryptCbcHmac({
    required List<int> encKey,
    required List<int> macKey,
    required List<int> iv,
    required List<int> ciphertext,
    required List<int> mac,
    required List<int> aad,
  }) async {
    if (encKey.length != 32 || macKey.length != 32) {
      throw ArgumentError('AES-256-CBC + HMAC-SHA256 requires 32-byte keys');
    }
    if (iv.length != 16 || mac.length != 32 || ciphertext.isEmpty) {
      throw const FormatException('Malformed AES-CBC-HMAC payload');
    }
    final macInput = Uint8List(aad.length + iv.length + ciphertext.length)
      ..setAll(0, aad)
      ..setAll(aad.length, iv)
      ..setAll(aad.length + iv.length, ciphertext);
    final expectedMac = await hmacSha256(macKey, macInput);
    if (!constantTimeEquals(expectedMac, mac)) {
      throw const SecurityVerificationException(
        'MAC verification failed (tampered or wrong key)',
      );
    }
    final clear = await _aesCbcRaw.decrypt(
      SecretBox(ciphertext, nonce: iv, mac: Mac.empty),
      secretKey: SecretKey(encKey),
    );
    return Uint8List.fromList(clear);
  }

  /// AES-256-GCM sealing: returns `nonce(12) || ciphertext || tag(16)`.
  static Future<Uint8List> sealGcm({
    required List<int> key,
    required List<int> plaintext,
    required List<int> aad,
  }) async {
    final nonce = randomBytes(12);
    final box = await _aesGcm.encrypt(
      plaintext,
      secretKey: SecretKey(key),
      nonce: nonce,
      aad: aad,
    );
    return Uint8List.fromList(box.concatenation());
  }

  /// Verifies and decrypts an AES-256-GCM [sealedBlob] produced by [sealGcm].
  static Future<Uint8List> openGcm({
    required List<int> key,
    required List<int> sealedBlob,
    required List<int> aad,
  }) async {
    if (sealedBlob.length < 12 + 16) {
      throw const FormatException('Sealed GCM blob is too short');
    }
    final box = SecretBox.fromConcatenation(
      sealedBlob,
      nonceLength: 12,
      macLength: 16,
    );
    try {
      final plain = await _aesGcm.decrypt(
        box,
        secretKey: SecretKey(key),
        aad: aad,
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      throw const SecurityVerificationException(
        'AES-GCM authentication failed',
      );
    }
  }
}

/// Domain-separated AES-256-GCM server vault backed by a 256-bit master key.
final class ServerVault {
  ServerVault._(
    this._templatesKey,
    this._stationKeysKey,
    this._deviceKeysKey,
    this._auditHmacKey,
  );

  final Uint8List _templatesKey;
  final Uint8List _stationKeysKey;
  final Uint8List _deviceKeysKey;
  final Uint8List _auditHmacKey;

  /// Derives isolated domain keys from [masterKey] using HKDF-SHA256.
  static Future<ServerVault> fromMasterKey(List<int> masterKey) async {
    if (masterKey.length != 32) {
      throw ArgumentError('Master key must be exactly 32 bytes');
    }
    final templatesKey = await EvmCrypto.hkdfSha256(
      ikm: masterKey,
      info: utf8.encode('EVM_VAULT_TEMPLATES'),
    );
    final stationKeysKey = await EvmCrypto.hkdfSha256(
      ikm: masterKey,
      info: utf8.encode('EVM_VAULT_STATION_KEYS'),
    );
    final deviceKeysKey = await EvmCrypto.hkdfSha256(
      ikm: masterKey,
      info: utf8.encode('EVM_VAULT_DEVICE_KEYS'),
    );
    final auditHmacKey = await EvmCrypto.hkdfSha256(
      ikm: masterKey,
      info: utf8.encode('EVM_AUDIT_CHAIN_HMAC'),
    );
    return ServerVault._(
      templatesKey,
      stationKeysKey,
      deviceKeysKey,
      auditHmacKey,
    );
  }

  /// Seals a voter fingerprint [template] bound to [stationId] and [ref].
  Future<Uint8List> sealTemplate(
    List<int> template, {
    required String stationId,
    required String ref,
  }) => EvmCrypto.sealGcm(
    key: _templatesKey,
    plaintext: template,
    aad: utf8.encode('tmpl|$stationId|$ref'),
  );

  /// Opens a sealed fingerprint template [blob] for [stationId] and [ref].
  Future<Uint8List> openTemplate(
    List<int> blob, {
    required String stationId,
    required String ref,
  }) => EvmCrypto.openGcm(
    key: _templatesKey,
    sealedBlob: blob,
    aad: utf8.encode('tmpl|$stationId|$ref'),
  );

  /// Seals a 32-byte station signing [key] for [stationId] and [cycleNo].
  Future<Uint8List> sealStationKey(
    List<int> key, {
    required String stationId,
    required int cycleNo,
  }) => EvmCrypto.sealGcm(
    key: _stationKeysKey,
    plaintext: key,
    aad: utf8.encode('stationkey|$stationId|$cycleNo'),
  );

  /// Opens a sealed station signing key [blob] for [stationId] and [cycleNo].
  Future<Uint8List> openStationKey(
    List<int> blob, {
    required String stationId,
    required int cycleNo,
  }) => EvmCrypto.openGcm(
    key: _stationKeysKey,
    sealedBlob: blob,
    aad: utf8.encode('stationkey|$stationId|$cycleNo'),
  );

  /// Seals a 32-byte Device Master Key [key] bound to [deviceId].
  Future<Uint8List> sealDeviceKey(List<int> key, {required String deviceId}) =>
      EvmCrypto.sealGcm(
        key: _deviceKeysKey,
        plaintext: key,
        aad: utf8.encode('devkey|$deviceId'),
      );

  /// Opens a sealed Device Master Key [blob] bound to [deviceId].
  Future<Uint8List> openDeviceKey(List<int> blob, {required String deviceId}) =>
      EvmCrypto.openGcm(
        key: _deviceKeysKey,
        sealedBlob: blob,
        aad: utf8.encode('devkey|$deviceId'),
      );

  /// Signs an audit chain [entryHashHex] using the vault audit HMAC key.
  Future<String> signAuditHash(String entryHashHex) =>
      EvmCrypto.hmacSha256Hex(_auditHmacKey, utf8.encode(entryHashHex));

  /// Verifies [expectedMacHex] over [entryHashHex] in constant time.
  Future<bool> verifyAuditHash(
    String entryHashHex,
    String expectedMacHex,
  ) async {
    final actual = await EvmCrypto.hmacSha256(
      _auditHmacKey,
      utf8.encode(entryHashHex),
    );
    final expected = EvmCrypto.hexToBytes(expectedMacHex);
    return EvmCrypto.constantTimeEquals(actual, expected);
  }
}

/// Memory-hard Argon2id password hashing using PHC encoded format.
final class PasswordHasher {
  /// Creates a [PasswordHasher] with OWASP Argon2id baseline parameters.
  const PasswordHasher({
    this.memorySizeKB = 19456, // 19 MiB (OWASP Argon2id baseline)
    this.iterations = 2,
    this.parallelism = 1,
  });

  /// Fast profile reserved for automated test suites.
  const PasswordHasher.fastForTesting()
    : memorySizeKB = 256,
      iterations = 1,
      parallelism = 1;

  /// Memory cost in kibibytes.
  final int memorySizeKB;

  /// Number of Argon2id passes.
  final int iterations;

  /// Degree of parallelism.
  final int parallelism;

  /// Hashes [password] with a fresh 16-byte CSPRNG salt into PHC format.
  String hashPassword(String password) {
    final salt = EvmCrypto.randomBytes(16);
    final argon2 = hl.Argon2(
      salt: salt,
      hashLength: 32,
      iterations: iterations,
      parallelism: parallelism,
      memorySizeKB: memorySizeKB,
    );
    return argon2.encode(utf8.encode(password));
  }

  /// Verifies [password] against a PHC-encoded Argon2id hash [phcEncoded].
  bool verifyPassword(String password, String phcEncoded) {
    if (phcEncoded.isEmpty) return false;
    try {
      return hl.argon2Verify(phcEncoded, utf8.encode(password));
    } on Object {
      return false;
    }
  }
}

/// Exception thrown when a MAC, signature, or replay check fails.
class SecurityVerificationException implements Exception {
  /// Creates a [SecurityVerificationException] with [message].
  const SecurityVerificationException(this.message);

  /// Description of the verification failure.
  final String message;

  @override
  String toString() => 'SecurityVerificationException: $message';
}
