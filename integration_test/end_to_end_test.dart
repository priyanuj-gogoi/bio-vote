import 'dart:convert';
import 'dart:io';

import 'package:bio_vote/evm_server.dart';
import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:bio_vote_serial/bio_vote_serial.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory tempDir;
  late Directory webDir;
  late SimulatedEvmDevice simDevice;
  late EvmServerApp serverApp;
  late String baseUrl;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('bio_vote_it_');
    webDir = Directory(p.join(Directory.current.path, 'web'));
    simDevice = SimulatedEvmDevice(portName: 'IT-COM1');

    serverApp = await EvmServerApp.create(
      dataDir: tempDir,
      webDir: webDir,
      passwordHasher: const PasswordHasher.fastForTesting(),
      transportFactory: (port) {
        if (port == 'IT-COM1') return simDevice;
        throw StateError('Unexpected port: $port');
      },
      portLister: () => const [
        SerialPortInfo(portName: 'IT-COM1', description: 'Integration E2E'),
      ],
    );

    final bound = await serverApp.serve(
      address: InternetAddress.loopbackIPv4,
      port: 0,
    );
    baseUrl = 'http://127.0.0.1:${bound.port}';
  });

  tearDown(() async {
    await serverApp.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  Future<http.Response> req(
    String method,
    String path, {
    String? token,
    Object? jsonBody,
  }) {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'X-Session-Token': ?token,
      if (jsonBody != null) 'Content-Type': 'application/json',
    };
    final body = jsonBody != null ? jsonEncode(jsonBody) : null;
    return switch (method) {
      'GET' => http.get(uri, headers: headers),
      'POST' => http.post(uri, headers: headers, body: body),
      'PUT' => http.put(uri, headers: headers, body: body),
      'PATCH' => http.patch(uri, headers: headers, body: body),
      'DELETE' => http.delete(uri, headers: headers),
      _ => throw ArgumentError('Unsupported HTTP method: $method'),
    };
  }

  Future<String> login(String username, String password) async {
    final res = await req(
      'POST',
      '/api/auth/login',
      jsonBody: {'username': username, 'password': password},
    );
    expect(res.statusCode, equals(200));
    return (jsonDecode(res.body) as Map<String, dynamic>)['session_token']
        as String;
  }

  test(
    'multi-role RBAC election workflow from bootstrap to audited result',
    () async {
      // Loopback bootstrap needs no token and deletes admin_token.txt.
      final bootRes = await req(
        'POST',
        '/api/auth/bootstrap',
        jsonBody: {
          'username': 'rootadmin',
          'password': 'RootAdminPassword#2026',
        },
      );
      expect(bootRes.statusCode, equals(201));
      final rootToken =
          (jsonDecode(bootRes.body) as Map<String, dynamic>)['session_token']
              as String;
      expect(File(p.join(tempDir.path, 'admin_token.txt')).existsSync(), false);

      // Provision one account per authority role.
      for (final entry in const [
        ('stadmin', 'station_admin'),
        ('voterops', 'voter_officer'),
        ('candops', 'candidate_officer'),
        ('elecops', 'election_officer'),
        ('auditor', 'auditor'),
      ]) {
        final createRes = await req(
          'POST',
          '/api/users',
          token: rootToken,
          jsonBody: {
            'username': entry.$1,
            'password': 'RolePassword#2026',
            'role': entry.$2,
          },
        );
        expect(createRes.statusCode, equals(201));
      }

      final stationAdmin = await login('stadmin', 'RolePassword#2026');
      final voterOfficer = await login('voterops', 'RolePassword#2026');
      final candOfficer = await login('candops', 'RolePassword#2026');
      final electionOfficer = await login('elecops', 'RolePassword#2026');
      final auditor = await login('auditor', 'RolePassword#2026');

      // Station admin creates station and pairs device.
      expect(
        (await req(
          'POST',
          '/api/stations',
          token: stationAdmin,
          jsonBody: {'station_id': 'ST100', 'name': 'Integration Hall'},
        )).statusCode,
        equals(201),
      );
      expect(
        (await req(
          'POST',
          '/api/device/pair',
          token: stationAdmin,
          jsonBody: {'port_name': 'IT-COM1'},
        )).statusCode,
        equals(200),
      );

      // Candidate officer sets candidates; voter officer cannot.
      expect(
        (await req(
          'PUT',
          '/api/stations/ST100/candidates',
          token: voterOfficer,
          jsonBody: {
            'names': ['Alpha', 'Beta'],
          },
        )).statusCode,
        equals(403),
      );
      expect(
        (await req(
          'PUT',
          '/api/stations/ST100/candidates',
          token: candOfficer,
          jsonBody: {
            'names': ['Alpha', 'Beta'],
          },
        )).statusCode,
        equals(200),
      );

      // Voter officer enrolls 3 voters.
      final t1 = EvmCrypto.randomBytes(768);
      final t2 = EvmCrypto.randomBytes(768);
      final t3 = EvmCrypto.randomBytes(768);
      simDevice.scriptedEnrollTemplates.addAll([t1, t2, t3]);

      for (final v in const [
        ('Voter A', 'ID-101'),
        ('Voter B', 'ID-102'),
        ('Voter C', 'ID-103'),
      ]) {
        expect(
          (await req(
            'POST',
            '/api/stations/ST100/enroll',
            token: voterOfficer,
            jsonBody: {'name': v.$1, 'voter_id': v.$2},
          )).statusCode,
          equals(201),
        );
      }

      // Station admin loads station and starts polling.
      expect(
        (await req(
          'POST',
          '/api/stations/ST100/device-load',
          token: stationAdmin,
        )).statusCode,
        equals(200),
      );
      expect(
        (await req('POST', '/api/device/start', token: stationAdmin))
            .statusCode,
        equals(200),
      );

      // Standalone votes cast on the device (2 for Alpha, 1 for Beta).
      simDevice
        ..castSimulatedVote(voterRef: 'V001', candidateIndex: 0)
        ..castSimulatedVote(voterRef: 'V002', candidateIndex: 0)
        ..castSimulatedVote(voterRef: 'V003', candidateIndex: 1);

      // Election officer closes and collects the signed result.
      final collectRes = await req(
        'POST',
        '/api/stations/ST100/device-collect-result',
        token: electionOfficer,
      );
      expect(collectRes.statusCode, equals(200));
      final collected = jsonDecode(collectRes.body) as Map<String, dynamic>;
      expect(collected['verified'], isTrue);
      expect(collected['voted'], equals(3));
      expect(
        collected['tallies'],
        equals([
          {'position': 1, 'name': 'Alpha', 'votes': 2},
          {'position': 2, 'name': 'Beta', 'votes': 1},
        ]),
      );

      // Auditor verifies analytics and cryptographic audit hash chain.
      final analyticsRes = await req('GET', '/api/analytics', token: auditor);
      expect(analyticsRes.statusCode, equals(200));
      final totals =
          (jsonDecode(analyticsRes.body) as Map<String, dynamic>)['totals']
              as Map<String, dynamic>;
      expect(totals['completed_stations'], equals(1));
      expect(totals['voted_verified'], equals(3));

      final auditRes = await req('GET', '/api/audit/verify', token: auditor);
      expect(auditRes.statusCode, equals(200));
      expect(
        (jsonDecode(auditRes.body) as Map<String, dynamic>)['valid'],
        isTrue,
      );

      // Auditor cannot wipe device or mutate stations.
      expect(
        (await req('POST', '/api/device/wipe', token: auditor)).statusCode,
        equals(403),
      );
    },
  );
}
