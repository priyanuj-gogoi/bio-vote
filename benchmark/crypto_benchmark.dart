import 'dart:convert';
import 'dart:io';

import 'package:bio_vote_protocol/bio_vote_protocol.dart';

Future<void> _measure(
  String label,
  int iterations,
  Future<void> Function(int i) action,
) async {
  // Warm up JIT before timing.
  await action(0);

  final sw = Stopwatch()..start();
  for (var i = 0; i < iterations; i++) {
    await action(i);
  }
  sw.stop();

  final totalMs = sw.elapsedMicroseconds / 1000.0;
  final avgMs = totalMs / iterations;
  final opsPerSec = iterations / (sw.elapsedMicroseconds / 1000000.0);
  stdout.writeln(
    '${label.padRight(34)} '
    '${iterations.toString().padLeft(5)} ops  '
    '${totalMs.toStringAsFixed(1).padLeft(8)} ms  '
    '${avgMs.toStringAsFixed(3).padLeft(8)} ms/op  '
    '${opsPerSec.toStringAsFixed(0).padLeft(7)} ops/s',
  );
}

Future<void> main() async {
  stdout
    ..writeln('Bio-Vote Cryptographic Benchmark')
    ..writeln('=' * 76);

  final encKey = EvmCrypto.randomBytes(32);
  final macKey = EvmCrypto.randomBytes(32);
  final masterKey = EvmCrypto.randomBytes(32);
  final stationKey = EvmCrypto.randomBytes(32);
  final dmk = EvmCrypto.randomBytes(32);
  final serverNonce = EvmCrypto.randomBytes(32);
  final deviceNonce = EvmCrypto.randomBytes(32);
  final template = EvmCrypto.randomBytes(EvmLimits.templateBytes);
  final aad = utf8.encode('BENCH|VOTER|001');

  final vault = await ServerVault.fromMasterKey(masterKey);
  final derived = await EvmSessionKeys.derive(
    deviceId: 'EVM-S3-BENCH',
    deviceMasterKey: dmk,
    serverNonce: serverNonce,
    deviceNonce: deviceNonce,
  );
  final serverCodec = EvmSecureChannelCodec.server(derived.keys);
  final deviceCodec = EvmSecureChannelCodec.device(derived.keys);
  final sampleCommand = 'VOTER_ADD V001 ${EvmCrypto.bytesToHex(template)}';

  final refsList = List.generate(
    31,
    (i) => 'V${(i + 1).toString().padLeft(3, '0')}',
  );
  final resultBody =
      'station=ST01;cycle=1;t=12,19;voted=31;refs=${refsList.join(',')}';
  final resultMac = await EvmCrypto.hmacSha256Hex(
    stationKey,
    utf8.encode(resultBody),
  );
  final expectedRefs = refsList.toSet();

  const fastHasher = PasswordHasher.fastForTesting();
  final samplePhc = fastHasher.hashPassword('BenchPassword#2026');

  await _measure('CBC+HMAC 768B roundtrip', 250, (_) async {
    final sealed = await EvmCrypto.encryptCbcHmac(
      encKey: encKey,
      macKey: macKey,
      plaintext: template,
      aad: aad,
    );
    await EvmCrypto.decryptCbcHmac(
      encKey: encKey,
      macKey: macKey,
      iv: sealed.iv,
      ciphertext: sealed.ciphertext,
      mac: sealed.mac,
      aad: aad,
    );
  });

  await _measure('ServerVault seal+open 768B', 250, (_) async {
    final blob = await vault.sealTemplate(
      template,
      stationId: 'ST01',
      ref: 'V001',
    );
    await vault.openTemplate(blob, stationId: 'ST01', ref: 'V001');
  });

  await _measure('E2EE frame encode+decode', 250, (_) async {
    final wire = await serverCodec.encodeLine(sampleCommand);
    await deviceCodec.decodeLine(wire);
  });

  await _measure('ResultVerifier HMAC verify', 500, (_) async {
    await ResultVerifier.verify(
      body: resultBody,
      macHex: resultMac,
      stationKey: stationKey,
      expectedStationId: 'ST01',
      candidateCount: 2,
      enrolledVoterRefs: expectedRefs,
      expectedCycleNo: 1,
    );
  });

  await _measure('Argon2id hash (fast test params)', 5, (_) async {
    fastHasher.hashPassword('BenchPassword#2026');
  });

  await _measure('Argon2id verify (fast test params)', 5, (_) async {
    fastHasher.verifyPassword('BenchPassword#2026', samplePhc);
  });
}
