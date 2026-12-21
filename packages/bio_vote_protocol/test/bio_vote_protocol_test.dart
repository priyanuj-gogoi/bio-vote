import 'dart:convert';
import 'dart:typed_data';

import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:test/test.dart';

void main() {
  group('EvmCrypto & ServerVault', () {
    test('AES-256-CBC + HMAC-SHA256 roundtrip and tamper rejection', () async {
      final encKey = EvmCrypto.randomBytes(32);
      final macKey = EvmCrypto.randomBytes(32);
      final aad = utf8.encode('EVM_FRAME|S2D|0000000000000001');
      final plain = utf8.encode('VOTER_ADD V001 ${'ab' * 768}');

      final sealed = await EvmCrypto.encryptCbcHmac(
        encKey: encKey,
        macKey: macKey,
        plaintext: plain,
        aad: aad,
      );
      final opened = await EvmCrypto.decryptCbcHmac(
        encKey: encKey,
        macKey: macKey,
        iv: sealed.iv,
        ciphertext: sealed.ciphertext,
        mac: sealed.mac,
        aad: aad,
      );
      expect(opened, equals(plain));

      final tamperedCt = Uint8List.fromList(sealed.ciphertext);
      tamperedCt[0] ^= 0x01;
      await expectLater(
        () => EvmCrypto.decryptCbcHmac(
          encKey: encKey,
          macKey: macKey,
          iv: sealed.iv,
          ciphertext: tamperedCt,
          mac: sealed.mac,
          aad: aad,
        ),
        throwsA(isA<SecurityVerificationException>()),
      );
    });

    test(
      'ServerVault domain separation prevents cross-context opening',
      () async {
        final master = EvmCrypto.randomBytes(32);
        final vault = await ServerVault.fromMasterKey(master);
        final tmpl = EvmCrypto.randomBytes(768);
        final sealed = await vault.sealTemplate(
          tmpl,
          stationId: 'ST01',
          ref: 'V001',
        );

        expect(
          await vault.openTemplate(sealed, stationId: 'ST01', ref: 'V001'),
          equals(tmpl),
        );
        await expectLater(
          () => vault.openTemplate(sealed, stationId: 'ST02', ref: 'V001'),
          throwsA(isA<SecurityVerificationException>()),
        );
      },
    );

    test('Argon2id hashes and verifies passwords', () {
      const hasher = PasswordHasher.fastForTesting();
      final encoded = hasher.hashPassword('MilitaryGrade#2026!');
      expect(encoded, startsWith(r'$argon2id$'));
      expect(hasher.verifyPassword('MilitaryGrade#2026!', encoded), isTrue);
      expect(hasher.verifyPassword('WrongPassword', encoded), isFalse);
    });
  });

  group('EvmSecureChannelCodec', () {
    test(
      'mutual key derivation, encryption, and strict replay protection',
      () async {
        final dmk = EvmCrypto.randomBytes(32);
        final ns = EvmCrypto.randomBytes(32);
        final nd = EvmCrypto.randomBytes(32);

        final hostDerived = await EvmSessionKeys.derive(
          deviceId: 'EVM-S3-001',
          deviceMasterKey: dmk,
          serverNonce: ns,
          deviceNonce: nd,
        );
        final devDerived = await EvmSessionKeys.derive(
          deviceId: 'EVM-S3-001',
          deviceMasterKey: dmk,
          serverNonce: ns,
          deviceNonce: nd,
        );
        expect(hostDerived.deviceProofHex, equals(devDerived.deviceProofHex));
        expect(hostDerived.serverProofHex, equals(devDerived.serverProofHex));

        final serverCodec = EvmSecureChannelCodec.server(hostDerived.keys);
        final deviceCodec = EvmSecureChannelCodec.device(devDerived.keys);

        final wire1 = await serverCodec.encodeLine('PING');
        expect(wire1, startsWith('SEC 0000000000000001 '));
        expect(await deviceCodec.decodeLine(wire1), equals('PING'));

        // Replaying wire1 must fail sequence check
        await expectLater(
          () => deviceCodec.decodeLine(wire1),
          throwsA(isA<SecurityVerificationException>()),
        );

        final reply1 = await deviceCodec.encodeLine(
          'OK BIOVOTE fw=1.0.0 proto=1 state=EMPTY',
        );
        expect(
          await serverCodec.decodeLine(reply1),
          equals('OK BIOVOTE fw=1.0.0 proto=1 state=EMPTY'),
        );
      },
    );
  });

  group('ResultVerifier', () {
    test(
      'accepts valid signed result and rejects tampered/inconsistent ones',
      () async {
        final key = EvmCrypto.randomBytes(32);
        const body = 'station=ST01;cycle=1;t=2,1,0;voted=3;refs=V001,V002,V003';
        final mac = await EvmCrypto.hmacSha256Hex(key, utf8.encode(body));

        final ok = await ResultVerifier.verify(
          stationKey: key,
          enrolledVoterRefs: {'V001', 'V002', 'V003'},
          candidateCount: 3,
          expectedStationId: 'ST01',
          expectedCycleNo: 1,
          body: body,
          macHex: mac,
        );
        expect(ok.verified, isTrue);
        expect(ok.tallies, equals([2, 1, 0]));

        final badSig = await ResultVerifier.verify(
          stationKey: key,
          enrolledVoterRefs: {'V001', 'V002', 'V003'},
          candidateCount: 3,
          expectedStationId: 'ST01',
          expectedCycleNo: 1,
          body: 'station=ST01;cycle=1;t=3,0,0;voted=3;refs=V001,V002,V003',
          macHex: mac,
        );
        expect(badSig.verified, isFalse);
        expect(badSig.macOk, isFalse);

        const dupBody = 'station=ST01;cycle=1;t=1,1,0;voted=2;refs=V001,V001';
        final dupMac = await EvmCrypto.hmacSha256Hex(key, utf8.encode(dupBody));
        final dup = await ResultVerifier.verify(
          stationKey: key,
          enrolledVoterRefs: {'V001', 'V002', 'V003'},
          candidateCount: 3,
          expectedStationId: 'ST01',
          expectedCycleNo: 1,
          body: dupBody,
          macHex: dupMac,
        );
        expect(dup.verified, isFalse);
        expect(dup.issues, contains(contains('more than once')));
      },
    );
  });
}
