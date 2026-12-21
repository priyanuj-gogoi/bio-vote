import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:bio_vote_serial/bio_vote_serial.dart';
import 'package:test/test.dart';

void main() {
  test('NativeSerialTransport.listAvailablePorts runs without error', () {
    final ports = NativeSerialTransport.listAvailablePorts();
    expect(ports, isA<List<SerialPortInfo>>());
  });

  test(
    'EvmDeviceClient full pairing, E2EE session, voting, and result flow',
    () async {
      final sim = SimulatedEvmDevice(deviceId: 'EVM-S3-TEST01');
      final client = EvmDeviceClient(sim);
      final dmk = EvmCrypto.randomBytes(32);

      final initial = await client.connect();
      expect(initial.state, equals(DeviceState.unpaired));
      expect(initial.authenticated, isFalse);

      await client.pairNewDevice(
        deviceId: 'EVM-S3-TEST01',
        deviceMasterKey: dmk,
      );
      expect(client.isAuthenticated, isTrue);

      final info1 = await client.info();
      expect(info1.state, equals(DeviceState.empty));

      final enrolled = await client.enroll();
      expect(enrolled.templateHex.length, equals(1536));

      // Duplicate check matches self and rejects different template
      await client.dupSet(enrolled.templateHex);
      final dupYes = await client.dupCompare(enrolled.templateHex);
      expect(dupYes.duplicate, isTrue);
      final otherTmpl = EvmCrypto.bytesToHex(EvmCrypto.randomBytes(768));
      final dupNo = await client.dupCompare(otherTmpl);
      expect(dupNo.duplicate, isFalse);
      await client.dupClear();

      // Load station
      final stationKey = EvmCrypto.randomBytes(32);
      final stationKeyHex = EvmCrypto.bytesToHex(stationKey);
      await client.stationBegin('ST01');
      await client.voterAdd('V001', enrolled.templateHex);
      await client.voterAdd('V002', otherTmpl);
      await client.setCandidates(['Alpha', 'Beta', 'Gamma']);
      await client.stationCommit(stationKeyHex);

      final bench = await client.bench();
      expect(bench, contains('voters=2'));

      await client.startVoting();
      sim
        ..castSimulatedVote(voterRef: 'V001', candidateIndex: 0)
        ..castSimulatedVote(voterRef: 'V002', candidateIndex: 2);

      await client.closeVoting(stationKeyHex);
      final resultLine = await client.fetchResult();
      final parsed = ResultVerifier.parseResultLine(resultLine);
      expect(parsed, isNotNull);

      final verified = await ResultVerifier.verify(
        stationKey: stationKey,
        enrolledVoterRefs: {'V001', 'V002'},
        candidateCount: 3,
        expectedStationId: 'ST01',
        expectedCycleNo: 1,
        body: parsed!.body,
        macHex: parsed.macHex,
      );
      expect(verified.verified, isTrue);
      expect(verified.tallies, equals([1, 0, 1]));

      await client.wipe();
      expect((await client.info()).state, equals(DeviceState.empty));
      await client.disconnect();
    },
  );

  test(
    'EvmDeviceClient parses UNPAIRED default and corrupt status flag',
    () async {
      final sim = SimulatedEvmDevice();
      final client = EvmDeviceClient(sim);

      final initial = await client.connect();
      expect(initial.deviceId, equals('UNPAIRED'));
      expect(initial.state, equals(DeviceState.unpaired));
      expect(initial.corrupt, isFalse);

      final dmk = EvmCrypto.randomBytes(32);
      await client.pairNewDevice(deviceId: 'EVM-S3-CORR', deviceMasterKey: dmk);
      sim.corrupt = true;
      final infoCorrupt = await client.info();
      expect(infoCorrupt.corrupt, isTrue);

      await expectLater(client.startVoting, throwsA(isA<StateError>()));
      await client.wipe();
      expect((await client.info()).corrupt, isFalse);
      await client.disconnect();
    },
  );

  test('EvmDeviceClient rejects mismatched device master key', () async {
    final realKey = EvmCrypto.randomBytes(32);
    final wrongKey = EvmCrypto.randomBytes(32);
    final sim = SimulatedEvmDevice(
      deviceId: 'EVM-S3-LOCKED',
      deviceMasterKey: realKey,
    );
    final client = EvmDeviceClient(sim);

    await expectLater(
      () => client.connect(lookupDeviceKey: (_) async => wrongKey),
      throwsA(isA<SecurityVerificationException>()),
    );
    await client.disconnect();
  });
}
