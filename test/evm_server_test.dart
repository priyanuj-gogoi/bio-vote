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
  late String adminToken;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('evm_server_test_');
    webDir = Directory(p.join(Directory.current.path, 'web'));

    simDevice = SimulatedEvmDevice(portName: 'VIRTUAL-COM3');
    adminToken = 'test-bootstrap-token-12345';

    serverApp = await EvmServerApp.create(
      dataDir: tempDir,
      webDir: webDir,
      adminTokenOverride: adminToken,
      passwordHasher: const PasswordHasher.fastForTesting(),
      transportFactory: (port) {
        if (port == 'VIRTUAL-COM3') return simDevice;
        throw StateError('Unknown test port $port');
      },
      portLister: () => const [
        SerialPortInfo(
          portName: 'VIRTUAL-COM3',
          description: 'Virtual ESP32-S3 USB Serial',
        ),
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
    Map<String, String>? headers,
    Object? jsonBody,
  }) {
    final uri = Uri.parse('$baseUrl$path');
    final hdrs = <String, String>{
      'X-Session-Token': ?token,
      if (jsonBody != null) 'Content-Type': 'application/json',
      ...?headers,
    };
    final encoded = jsonBody != null ? jsonEncode(jsonBody) : null;
    return switch (method) {
      'GET' => http.get(uri, headers: hdrs),
      'POST' => http.post(uri, headers: hdrs, body: encoded),
      'PUT' => http.put(uri, headers: hdrs, body: encoded),
      'PATCH' => http.patch(uri, headers: hdrs, body: encoded),
      'DELETE' => http.delete(uri, headers: hdrs),
      _ => throw ArgumentError('Unsupported $method'),
    };
  }

  Future<String> bootstrapSuperAdmin() async {
    final res = await req(
      'POST',
      '/api/auth/bootstrap',
      headers: {'X-Admin-Token': adminToken},
      jsonBody: {
        'username': 'chiefadmin',
        'password': 'SuperStrongPassword#2026',
      },
    );
    expect(res.statusCode, equals(201));
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['session_token'] as String;
  }

  test(
    'loopback bootstrap needs no token and cleans up admin_token.txt',
    () async {
      final tokenDir = Directory.systemTemp.createTempSync('evm_token_test_');
      EvmServerApp? localApp;
      try {
        localApp = await EvmServerApp.create(
          dataDir: tokenDir,
          webDir: webDir,
          passwordHasher: const PasswordHasher.fastForTesting(),
        );
        final tokenFile = File(p.join(tokenDir.path, 'admin_token.txt'));
        expect(localApp.adminToken, isNotNull);
        expect(tokenFile.existsSync(), isTrue);

        final bound = await localApp.serve(
          address: InternetAddress.loopbackIPv4,
          port: 0,
        );
        final url = Uri.parse('http://127.0.0.1:${bound.port}/api/auth/bootstrap');
        final res = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': 'localadmin',
            'password': 'LocalStrongPassword#2026',
          }),
        );
        expect(res.statusCode, equals(201));
        expect(localApp.adminToken, isNull);
        expect(tokenFile.existsSync(), isFalse);

        // Second bootstrap attempt is rejected with 409
        final second = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': 'otheradmin',
            'password': 'OtherStrongPassword#2026',
          }),
        );
        expect(second.statusCode, equals(409));

        await localApp.close();
        localApp = null;

        // Restarting after setup deletes any stale token file and exposes null
        tokenFile.writeAsStringSync('stale-token\n', flush: true);
        localApp = await EvmServerApp.create(
          dataDir: tokenDir,
          webDir: webDir,
          passwordHasher: const PasswordHasher.fastForTesting(),
        );
        expect(localApp.adminToken, isNull);
        expect(tokenFile.existsSync(), isFalse);
      } finally {
        await localApp?.close();
        if (tokenDir.existsSync()) {
          tokenDir.deleteSync(recursive: true);
        }
      }
    },
  );

  test('serves static web console without logos/icons and with security headers', () async {
    final res = await req('GET', '/');
    expect(res.statusCode, equals(200));
    expect(res.body, contains('Bio-Vote'));
    expect(res.body, isNot(contains('Fingerprint EVM')));
    expect(res.body, isNot(contains('EmbeddedVote')));
    expect(res.body, isNot(contains('<svg')));
    expect(res.body, isNot(contains('brand-mark')));
    expect(res.body, contains('./style.css'));
    expect(res.body, contains('./app.js'));
    expect(res.headers['x-frame-options'], equals('DENY'));
    expect(res.headers['x-content-type-options'], equals('nosniff'));
    expect(
      res.headers['content-security-policy'],
      contains("default-src 'self'"),
    );

    final cssRes = await req('GET', '/style.css');
    expect(cssRes.statusCode, equals(200));
    final rootJsRes = await req('GET', '/app.js');
    expect(rootJsRes.statusCode, equals(200));
    expect(rootJsRes.body, contains('refreshSerialPorts'));

    final jsRes = await req('GET', '/static/app.js');
    expect(jsRes.statusCode, equals(200));
    expect(jsRes.body, contains('refreshSerialPorts'));
  });

  test(
    'supports CORS and Private Network Access preflight for online UI',
    () async {
    final preflight = await http.Client().send(
      http.Request('OPTIONS', Uri.parse('$baseUrl/api/auth/login'))
        ..headers['Origin'] = 'https://example.github.io'
        ..headers['Access-Control-Request-Method'] = 'POST'
        ..headers['Access-Control-Request-Private-Network'] = 'true',
    );
    expect(preflight.statusCode, equals(204));
    expect(
      preflight.headers['access-control-allow-origin'],
      equals('https://example.github.io'),
    );
    expect(
      preflight.headers['access-control-allow-private-network'],
      equals('true'),
    );

    final health =
        jsonDecode((await req('GET', '/api/health')).body)
            as Map<String, dynamic>;
    expect(health['name'], equals('Bio-Vote'));
    expect(health['version'], equals('1.0.0'));
  });

  test(
    'returns descriptive error and solutions instead of Internal server error',
    () async {
      final token = await bootstrapSuperAdmin();
      final res = await req(
        'POST',
        '/api/device/connect',
        token: token,
        jsonBody: {'port_name': 'NONEXISTENT-PORT'},
      );
      expect(res.statusCode, equals(502));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      expect(body['detail'], isNot(equals('Internal server error')));
      expect(body['detail'], contains('Solution:'));
      expect(body['reason'], isA<String>());
      expect(body['solutions'] as List<dynamic>, isNotEmpty);
    },
  );

  test('bootstrap, Argon2id login, RBAC, and brute-force rate limit', () async {
    final status0 =
        jsonDecode((await req('GET', '/api/auth/status')).body)
            as Map<String, dynamic>;
    expect(status0['setup_required'], isTrue);
    expect(status0['setup_token_required'], isFalse);

    // Remote / proxied request must advertise and enforce setup token
    final remoteStatus =
        jsonDecode(
              (await req(
                'GET',
                '/api/auth/status',
                headers: {'X-Forwarded-For': '203.0.113.10'},
              )).body,
            )
            as Map<String, dynamic>;
    expect(remoteStatus['setup_required'], isTrue);
    expect(remoteStatus['setup_token_required'], isTrue);

    final missingRemoteBoot = await req(
      'POST',
      '/api/auth/bootstrap',
      headers: {'X-Forwarded-For': '203.0.113.10'},
      jsonBody: {'username': 'admin', 'password': 'ValidPassword1234'},
    );
    expect(missingRemoteBoot.statusCode, equals(401));

    // Spoofed loopback X-Forwarded-For still requires token
    final spoofedBoot = await req(
      'POST',
      '/api/auth/bootstrap',
      headers: {'X-Forwarded-For': '127.0.0.1'},
      jsonBody: {'username': 'admin', 'password': 'ValidPassword1234'},
    );
    expect(spoofedBoot.statusCode, equals(401));

    // Wrong bootstrap token rejected on remote request
    final badBoot = await req(
      'POST',
      '/api/auth/bootstrap',
      headers: {
        'X-Forwarded-For': '203.0.113.10',
        'X-Admin-Token': 'wrong-token',
      },
      jsonBody: {'username': 'admin', 'password': 'ValidPassword1234'},
    );
    expect(badBoot.statusCode, equals(401));

    final adminTok = await bootstrapSuperAdmin();
    expect(serverApp.adminToken, isNull);

    // Create an auditor account
    final createAud = await req(
      'POST',
      '/api/users',
      token: adminTok,
      jsonBody: {
        'username': 'auditor1',
        'password': 'AuditorPassword#2026',
        'role': 'auditor',
      },
    );
    expect(createAud.statusCode, equals(201));

    // Brute-force lockout on wrong password after 5 failures
    for (var i = 0; i < 5; i++) {
      final fail = await req(
        'POST',
        '/api/auth/login',
        jsonBody: {'username': 'auditor1', 'password': 'WrongPassword'},
      );
      expect(fail.statusCode, equals(401));
    }
    final locked = await req(
      'POST',
      '/api/auth/login',
      jsonBody: {'username': 'auditor1', 'password': 'AuditorPassword#2026'},
    );
    expect(locked.statusCode, equals(429));

    // Create voter_officer and verify RBAC restriction on staff & device load
    await req(
      'POST',
      '/api/users',
      token: adminTok,
      jsonBody: {
        'username': 'officer1',
        'password': 'OfficerPassword#2026',
        'role': 'voter_officer',
      },
    );
    final officerLogin =
        jsonDecode(
              (await req(
                'POST',
                '/api/auth/login',
                jsonBody: {
                  'username': 'officer1',
                  'password': 'OfficerPassword#2026',
                },
              )).body,
            )
            as Map<String, dynamic>;
    final officerTok = officerLogin['session_token'] as String;

    expect(
      (await req('GET', '/api/users', token: officerTok)).statusCode,
      equals(403),
    );
    expect(
      (await req(
        'POST',
        '/api/stations',
        token: officerTok,
        jsonBody: {'station_id': 'ST01', 'name': 'X'},
      )).statusCode,
      equals(403),
    );
  });

  test('full E2EE device serial election lifecycle, duplicate rejection, '
      'vault encryption, and audit chain', () async {
    final token = await bootstrapSuperAdmin();

    // 1. Discover ports and pair factory UNPAIRED ESP32-S3
    final portsRes = await req('GET', '/api/device/ports', token: token);
    expect(portsRes.statusCode, equals(200));
    final ports =
        (jsonDecode(portsRes.body) as Map<String, dynamic>)['ports']
            as List<dynamic>;
    expect(ports.length, equals(1));

    final pairRes = await req(
      'POST',
      '/api/device/pair',
      token: token,
      jsonBody: {'port_name': 'VIRTUAL-COM3'},
    );
    expect(pairRes.statusCode, equals(200));
    final pairJson = jsonDecode(pairRes.body) as Map<String, dynamic>;
    expect(pairJson['connected'], isTrue);
    expect(pairJson['authenticated'], isTrue);
    expect(
      (pairJson['device'] as Map<String, dynamic>)['device_id'],
      startsWith('EVM-S3-'),
    );

    // Reconnect test using stored AES-256-GCM sealed DMK
    expect(
      (await req('POST', '/api/device/disconnect', token: token)).statusCode,
      equals(200),
    );
    final connRes = await req(
      'POST',
      '/api/device/connect',
      token: token,
      jsonBody: {'port_name': 'VIRTUAL-COM3'},
    );
    expect(connRes.statusCode, equals(200));
    expect(
      (jsonDecode(connRes.body) as Map<String, dynamic>)['authenticated'],
      isTrue,
    );

    // 2. Create two stations and configure candidates
    expect(
      (await req(
        'POST',
        '/api/stations',
        token: token,
        jsonBody: {'station_id': 'ST01', 'name': 'Ward 1'},
      )).statusCode,
      equals(201),
    );
    expect(
      (await req(
        'POST',
        '/api/stations',
        token: token,
        jsonBody: {'station_id': 'ST02', 'name': 'Ward 2'},
      )).statusCode,
      equals(201),
    );
    expect(
      (await req(
        'PUT',
        '/api/stations/ST01/candidates',
        token: token,
        jsonBody: {
          'names': ['Alice', 'Bob', 'Charlie'],
        },
      )).statusCode,
      equals(200),
    );

    // 3. Enroll Voter 1 & 2 on ST01, verify cross-station duplicate check
    final tmpl1 = EvmCrypto.randomBytes(768);
    final tmpl2 = EvmCrypto.randomBytes(768);
    simDevice.scriptedEnrollTemplates.addAll([tmpl1, tmpl2, tmpl1]);

    final e1 = await req(
      'POST',
      '/api/stations/ST01/enroll',
      token: token,
      jsonBody: {
        'name': 'Voter One',
        'voter_id': 'EPIC001',
        'gender': 'Female',
      },
    );
    expect(e1.statusCode, equals(201));
    expect(
      (jsonDecode(e1.body) as Map<String, dynamic>)['ref'],
      equals('V001'),
    );

    final e2 = await req(
      'POST',
      '/api/stations/ST01/enroll',
      token: token,
      jsonBody: {'name': 'Voter Two', 'voter_id': 'EPIC002', 'gender': 'Male'},
    );
    expect(e2.statusCode, equals(201));

    // Attempt to enroll same finger (tmpl1) at ST02 -> rejected!
    final dup = await req(
      'POST',
      '/api/stations/ST02/enroll',
      token: token,
      jsonBody: {'name': 'Clone Person', 'voter_id': 'EPIC999'},
    );
    expect(dup.statusCode, equals(409));
    expect(dup.body, contains('Duplicate fingerprint'));

    // Verify templates are encrypted at rest on disk (never plaintext in DB)
    final dbBytes = File(p.join(tempDir.path, 'bio_vote.db')).readAsBytesSync();
    final tmplSnippet = tmpl1.sublist(0, 32);
    var foundPlaintext = false;
    for (var i = 0; i <= dbBytes.length - 32; i++) {
      var match = true;
      for (var j = 0; j < 32; j++) {
        if (dbBytes[i + j] != tmplSnippet[j]) {
          match = false;
          break;
        }
      }
      if (match) {
        foundPlaintext = true;
        break;
      }
    }
    expect(foundPlaintext, isFalse);

    // 4. Load ST01 onto device, benchmark, and start voting
    final loadRes = await req(
      'POST',
      '/api/stations/ST01/device-load',
      token: token,
    );
    expect(loadRes.statusCode, equals(200));

    final benchRes = await req('POST', '/api/device/bench', token: token);
    expect(benchRes.statusCode, equals(200));

    final startRes = await req('POST', '/api/device/start', token: token);
    expect(startRes.statusCode, equals(200));

    // 5. Simulate stand-alone physical voting on the ESP32-S3
    simDevice
      ..castSimulatedVote(voterRef: 'V001', candidateIndex: 0)
      ..castSimulatedVote(voterRef: 'V002', candidateIndex: 1);

    // 6. Close voting & collect signed result over E2EE serial
    final collectRes = await req(
      'POST',
      '/api/stations/ST01/device-collect-result',
      token: token,
    );
    expect(collectRes.statusCode, equals(200));
    final collected = jsonDecode(collectRes.body) as Map<String, dynamic>;
    expect(collected['verified'], isTrue);
    expect(collected['voted'], equals(2));

    // 7. Analytics check
    final analyticsRes = await req('GET', '/api/analytics', token: token);
    expect(analyticsRes.statusCode, equals(200));
    final analytics = jsonDecode(analyticsRes.body) as Map<String, dynamic>;
    final analyticsTotals = analytics['totals'] as Map<String, dynamic>;
    expect(analyticsTotals['completed_stations'], equals(1));
    expect(analyticsTotals['voted_verified'], equals(2));

    // 8. Station unlock is blocked while waiting period hasn't elapsed (423)
    final earlyUnlock = await req(
      'POST',
      '/api/stations/ST01/unlock',
      token: token,
    );
    expect(earlyUnlock.statusCode, equals(423));

    // 9. Verify tamper-evident cryptographic audit chain
    final verifyRes = await req('GET', '/api/audit/verify', token: token);
    expect(verifyRes.statusCode, equals(200));
    final verifyJson = jsonDecode(verifyRes.body) as Map<String, dynamic>;
    expect(verifyJson['valid'], isTrue);
    expect((verifyJson['entries_checked'] as int) >= 6, isTrue);

    // Tamper directly with an audit row in SQLite and verify detection!
    await serverApp.db.rawSqlite.execute(
      "UPDATE audit SET detail = 'TAMPERED' WHERE id = 1",
    );
    final tamperedRes = await req('GET', '/api/audit/verify', token: token);
    final tamperedJson = jsonDecode(tamperedRes.body) as Map<String, dynamic>;
    expect(tamperedJson['valid'], isFalse);
  });

  test('manual station lock, password change revokes sessions, and tampered '
      'result rejected', () async {
    final token = await bootstrapSuperAdmin();

    // Password change revokes old session token
    final pwRes = await req(
      'POST',
      '/api/auth/change-password',
      token: token,
      jsonBody: {
        'current_password': 'SuperStrongPassword#2026',
        'new_password': 'EvenStrongerPassword#2027',
      },
    );
    expect(pwRes.statusCode, equals(200));
    final newToken =
        (jsonDecode(pwRes.body) as Map<String, dynamic>)['session_token']
            as String;
    expect(
      (await req('GET', '/api/stations', token: token)).statusCode,
      equals(401),
    );
    expect(
      (await req('GET', '/api/stations', token: newToken)).statusCode,
      equals(200),
    );

    // Create station and test manual lock
    expect(
      (await req(
        'POST',
        '/api/stations',
        token: newToken,
        jsonBody: {'station_id': 'ST09', 'name': 'Lock Test'},
      )).statusCode,
      equals(201),
    );
    expect(
      (await req(
        'POST',
        '/api/stations/ST09/lock',
        token: newToken,
        jsonBody: {'locked': true},
      )).statusCode,
      equals(200),
    );
    expect(
      (await req(
        'PUT',
        '/api/stations/ST09/candidates',
        token: newToken,
        jsonBody: {
          'names': ['A', 'B'],
        },
      )).statusCode,
      equals(423),
    );
    expect(
      (await req(
        'POST',
        '/api/stations/ST09/lock',
        token: newToken,
        jsonBody: {'locked': false},
      )).statusCode,
      equals(200),
    );
    expect(
      (await req(
        'PUT',
        '/api/stations/ST09/candidates',
        token: newToken,
        jsonBody: {
          'names': ['A', 'B'],
        },
      )).statusCode,
      equals(200),
    );

    // Forged result line must be marked unverified and NOT lock the station
    final forged = await req(
      'POST',
      '/api/stations/ST09/result',
      token: newToken,
      jsonBody: {
        'line':
            'RESULT station=ST09;cycle=1;t=1,0;voted=1;refs=V001 ${'0' * 64}',
      },
    );
    expect(forged.statusCode, equals(200));
    final forgedJson = jsonDecode(forged.body) as Map<String, dynamic>;
    expect(forgedJson['verified'], isFalse);
    final stAfter =
        jsonDecode(
              (await req('GET', '/api/stations/ST09', token: newToken)).body,
            )
            as Map<String, dynamic>;
    expect(stAfter['status'], equals('draft'));
  });
}
