import 'dart:convert';
import 'dart:typed_data';

import 'package:bio_vote_protocol/src/crypto_primitives.dart';

/// Derived directional session keys for an authenticated E2EE serial session.
final class EvmSessionKeys {
  /// Creates an [EvmSessionKeys] bundle for [deviceId].
  const EvmSessionKeys({
    required this.deviceId,
    required this.s2dEncKey,
    required this.s2dMacKey,
    required this.d2sEncKey,
    required this.d2sMacKey,
  });

  /// Identifier of the authenticated EVM device.
  final String deviceId;

  /// Server-to-device AES-256-CBC encryption key.
  final Uint8List s2dEncKey;

  /// Server-to-device HMAC-SHA256 authentication key.
  final Uint8List s2dMacKey;

  /// Device-to-server AES-256-CBC encryption key.
  final Uint8List d2sEncKey;

  /// Device-to-server HMAC-SHA256 authentication key.
  final Uint8List d2sMacKey;

  /// Derives all 4 directional session keys and mutual auth proofs from
  /// [deviceMasterKey], [serverNonce], and [deviceNonce].
  static Future<
    ({EvmSessionKeys keys, String deviceProofHex, String serverProofHex})
  >
  derive({
    required String deviceId,
    required List<int> deviceMasterKey,
    required List<int> serverNonce,
    required List<int> deviceNonce,
  }) async {
    if (deviceMasterKey.length != 32 ||
        serverNonce.length != 32 ||
        deviceNonce.length != 32) {
      throw ArgumentError('DMK and both nonces must be 32 bytes');
    }
    final salt = Uint8List(64)
      ..setAll(0, serverNonce)
      ..setAll(32, deviceNonce);

    final s2dEnc = await EvmCrypto.hkdfSha256(
      ikm: deviceMasterKey,
      salt: salt,
      info: utf8.encode('EVM_S2D_ENC'),
    );
    final s2dMac = await EvmCrypto.hkdfSha256(
      ikm: deviceMasterKey,
      salt: salt,
      info: utf8.encode('EVM_S2D_MAC'),
    );
    final d2sEnc = await EvmCrypto.hkdfSha256(
      ikm: deviceMasterKey,
      salt: salt,
      info: utf8.encode('EVM_D2S_ENC'),
    );
    final d2sMac = await EvmCrypto.hkdfSha256(
      ikm: deviceMasterKey,
      salt: salt,
      info: utf8.encode('EVM_D2S_MAC'),
    );

    final nsHex = EvmCrypto.bytesToHex(serverNonce);
    final ndHex = EvmCrypto.bytesToHex(deviceNonce);

    final deviceProofHex = await EvmCrypto.hmacSha256Hex(
      d2sMac,
      utf8.encode('EVM_DEV_PROOF|$deviceId|$nsHex|$ndHex'),
    );
    final serverProofHex = await EvmCrypto.hmacSha256Hex(
      s2dMac,
      utf8.encode('EVM_SRV_PROOF|$deviceId|$ndHex|$nsHex'),
    );

    return (
      keys: EvmSessionKeys(
        deviceId: deviceId,
        s2dEncKey: s2dEnc,
        s2dMacKey: s2dMac,
        d2sEncKey: d2sEnc,
        d2sMacKey: d2sMac,
      ),
      deviceProofHex: deviceProofHex,
      serverProofHex: serverProofHex,
    );
  }
}

/// Stateful Encrypt-then-MAC frame codec with strict monotonic replay
/// protection.
///
/// Wire line format:
/// `SEC <seq_hex> <iv_hex(32)> <ct_b64> <mac_hex(64)>`
final class EvmSecureChannelCodec {
  /// Creates a server-side codec sending on `S2D` and receiving on `D2S`.
  EvmSecureChannelCodec.server(this.keys) : isServer = true;

  /// Creates a device-side codec sending on `D2S` and receiving on `S2D`.
  EvmSecureChannelCodec.device(this.keys) : isServer = false;

  /// Directional keys bound to this session.
  final EvmSessionKeys keys;

  /// Whether this endpoint is the host server (`true`) or device (`false`).
  final bool isServer;

  var _txSeq = 1;
  var _rxSeq = 1;

  /// Next outbound frame sequence number.
  int get txSequence => _txSeq;

  /// Next expected inbound frame sequence number.
  int get rxSequence => _rxSeq;

  /// Encrypts and MAC-authenticates [plaintextLine] into a `SEC` wire frame.
  Future<String> encodeLine(
    String plaintextLine, {
    Uint8List? ivOverride,
  }) async {
    final seq = _txSeq++;
    final seqHex = seq.toRadixString(16).padLeft(16, '0');
    final dir = isServer ? 'S2D' : 'D2S';
    final encKey = isServer ? keys.s2dEncKey : keys.d2sEncKey;
    final macKey = isServer ? keys.s2dMacKey : keys.d2sMacKey;

    final aad = utf8.encode('EVM_FRAME|$dir|$seqHex');
    final sealed = await EvmCrypto.encryptCbcHmac(
      encKey: encKey,
      macKey: macKey,
      plaintext: utf8.encode(plaintextLine),
      aad: aad,
      iv: ivOverride,
    );
    final ivHex = EvmCrypto.bytesToHex(sealed.iv);
    final ctB64 = base64Encode(sealed.ciphertext);
    final macHex = EvmCrypto.bytesToHex(sealed.mac);
    return 'SEC $seqHex $ivHex $ctB64 $macHex';
  }

  /// Verifies sequence monotonicity, MAC, and decrypts an incoming [wireLine].
  Future<String> decodeLine(String wireLine) async {
    final parts = wireLine.trim().split(' ');
    if (parts.length != 5 || parts[0] != 'SEC') {
      throw const FormatException('Expected SEC <seq> <iv> <ct> <mac>');
    }
    final seqHex = parts[1];
    final seq = int.tryParse(seqHex, radix: 16);
    if (seq == null || seqHex.length != 16 || seq != _rxSeq) {
      final expectedHex = _rxSeq.toRadixString(16).padLeft(16, '0');
      throw SecurityVerificationException(
        'Replay or sequence mismatch: got $seqHex, expected $expectedHex',
      );
    }

    final iv = EvmCrypto.hexToBytes(parts[2]);
    final ciphertext = base64Decode(parts[3]);
    final mac = EvmCrypto.hexToBytes(parts[4]);

    final dir = isServer ? 'D2S' : 'S2D';
    final encKey = isServer ? keys.d2sEncKey : keys.s2dEncKey;
    final macKey = isServer ? keys.d2sMacKey : keys.s2dMacKey;

    final aad = utf8.encode('EVM_FRAME|$dir|$seqHex');
    final plain = await EvmCrypto.decryptCbcHmac(
      encKey: encKey,
      macKey: macKey,
      iv: iv,
      ciphertext: ciphertext,
      mac: mac,
      aad: aad,
    );
    _rxSeq++;
    return utf8.decode(plain);
  }
}
