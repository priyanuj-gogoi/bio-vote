import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bio_vote/src/db/database.dart' hide Result;
import 'package:bio_vote/src/device/device_manager.dart';
import 'package:bio_vote/src/http/api_error.dart';
import 'package:bio_vote/src/security/rbac.dart';
import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:bio_vote_serial/bio_vote_serial.dart';
import 'package:drift/drift.dart';
import 'package:logging/logging.dart' as logging;
import 'package:path/path.dart' as p;
import 'package:relic/relic.dart';

/// Main Bio-Vote HTTP + WebSocket server built on Relic 2.0.1.
final class EvmServerApp {
  EvmServerApp._({
    required this.dataDir,
    required this.webDir,
    required this.db,
    required this.vault,
    required this.deviceManager,
    required this.passwordHasher,
    required this.rateLimiter,
    required File adminTokenFile,
    required String? adminToken,
  }) : _adminTokenFile = adminTokenFile,
       _adminToken = adminToken {
    _app = _buildRouter();
  }

  /// Persistent data vault directory containing `master.key` and `bio_vote.db`.
  final Directory dataDir;

  /// Static web administration console directory.
  final Directory webDir;

  /// Drift/SQLite persistence database.
  final EvmDatabase db;

  /// Domain-separated AES-256-GCM server vault.
  final ServerVault vault;

  /// Coordinator for the physically attached ESP32-S3 serial device.
  final DeviceManager deviceManager;

  /// Argon2id password hasher used for staff accounts.
  final PasswordHasher passwordHasher;

  /// Sliding-window login failure rate limiter.
  final LoginRateLimiter rateLimiter;

  /// One-time bootstrap token required for remote/non-loopback creation of
  /// the initial Super Admin. Cleared (and `admin_token.txt` removed) once
  /// setup is completed.
  String? get adminToken => _adminToken;

  final File _adminTokenFile;
  String? _adminToken;

  final _log = logging.Logger('EvmServerApp');
  late final RelicApp _app;

  /// Configured Relic HTTP/WebSocket application router.
  RelicApp get app => _app;

  /// Initializes data directory, master key vault, SQLite WAL database, and
  /// Relic router.
  static Future<EvmServerApp> create({
    required Directory dataDir,
    required Directory webDir,
    String? adminTokenOverride,
    PasswordHasher? passwordHasher,
    TransportFactory? transportFactory,
    List<SerialPortInfo> Function()? portLister,
  }) async {
    if (!dataDir.existsSync()) {
      dataDir.createSync(recursive: true);
    }

    final masterKeyFile = File(p.join(dataDir.path, 'master.key'));
    Uint8List masterKey;
    if (masterKeyFile.existsSync()) {
      masterKey = masterKeyFile.readAsBytesSync();
      if (masterKey.length != 32) {
        throw StateError('master.key is corrupt (must be 32 bytes)');
      }
    } else {
      masterKey = EvmCrypto.randomBytes(32);
      masterKeyFile.writeAsBytesSync(masterKey, flush: true);
    }

    final vault = await ServerVault.fromMasterKey(masterKey);
    final dbPath = p.join(dataDir.path, 'bio_vote.db');
    final db = await EvmDatabase.open(dbPath);
    final deviceManager = DeviceManager(
      db: db,
      vault: vault,
      transportFactory: transportFactory,
      portLister: portLister,
    );

    final tokenFile = File(p.join(dataDir.path, 'admin_token.txt'));
    final existingUsers = await (db.select(db.users)..limit(1)).get();
    final setupRequired = existingUsers.isEmpty;
    String? adminToken;
    if (setupRequired) {
      if (adminTokenOverride != null && adminTokenOverride.isNotEmpty) {
        adminToken = adminTokenOverride;
      } else if (tokenFile.existsSync()) {
        final existing = tokenFile.readAsStringSync().trim();
        if (existing.isNotEmpty) {
          adminToken = existing;
        } else {
          adminToken = EvmCrypto.randomToken(byteCount: 24);
          tokenFile.writeAsStringSync('$adminToken\n', flush: true);
        }
      } else {
        adminToken = EvmCrypto.randomToken(byteCount: 24);
        tokenFile.writeAsStringSync('$adminToken\n', flush: true);
      }
    } else {
      _deleteAdminTokenFile(tokenFile);
    }

    return EvmServerApp._(
      dataDir: dataDir,
      webDir: webDir,
      db: db,
      vault: vault,
      deviceManager: deviceManager,
      passwordHasher: passwordHasher ?? const PasswordHasher(),
      rateLimiter: LoginRateLimiter(),
      adminTokenFile: tokenFile,
      adminToken: adminToken,
    );
  }

  /// Starts listening for HTTP and WebSocket connections on [address]:[port].
  Future<RelicServer> serve({InternetAddress? address, int port = 8000}) =>
      _app.serve(address: address ?? InternetAddress.loopbackIPv4, port: port);

  /// Gracefully shuts down the HTTP server, device manager, and SQLite pool.
  Future<void> close() async {
    await _app.close(force: true);
    await deviceManager.dispose();
    await db.closeAll();
  }

  // ---------------- Router & Middleware ----------------

  RelicApp _buildRouter() {
    // Global error handler + military-grade HTTP security headers
    final app = RelicApp()..use('/', _securityAndErrorMiddleware());

    // Static assets & root SPA
    if (webDir.existsSync()) {
      app.injectAt(
        '/static',
        StaticHandler.directory(
          webDir,
          cacheControl: (_, _) => CacheControlHeader(noCache: true),
        ),
      );
      final indexFile = File(p.join(webDir.path, 'index.html'));
      if (indexFile.existsSync()) {
        app.get('/', (_) async {
          final html = await indexFile.readAsString();
          return Response.ok(
            body: Body.fromString(html, mimeType: MimeType.html),
          );
        });
      }
      final styleFile = File(p.join(webDir.path, 'style.css'));
      if (styleFile.existsSync()) {
        app.get('/style.css', (_) async {
          final css = await styleFile.readAsString();
          return Response.ok(
            body: Body.fromString(css, mimeType: MimeType.css),
          );
        });
      }
      final appJsFile = File(p.join(webDir.path, 'app.js'));
      if (appJsFile.existsSync()) {
        app.get('/app.js', (_) async {
          final js = await appJsFile.readAsString();
          return Response.ok(
            body: Body.fromString(js, mimeType: MimeType.javascript),
          );
        });
      }
    }

    final apiPaths = <String>{};
    void apiGet(String path, Handler handler) {
      apiPaths.add(path);
      app.get(path, handler);
    }

    void apiPost(String path, Handler handler) {
      apiPaths.add(path);
      app.post(path, handler);
    }

    void apiPut(String path, Handler handler) {
      apiPaths.add(path);
      app.put(path, handler);
    }

    void apiPatch(String path, Handler handler) {
      apiPaths.add(path);
      app.patch(path, handler);
    }

    void apiDelete(String path, Handler handler) {
      apiPaths.add(path);
      app.delete(path, handler);
    }

    // Health
    apiGet(
      '/api/health',
      (_) => _jsonResponse(200, {
        'ok': true,
        'name': 'Bio-Vote',
        'version': '1.0.0',
        'transport': 'device_serial_e2ee',
        'crypto': 'argon2id+aes256gcm+aes256cbc_hmac_sha256',
      }),
    );
    // Auth
    apiGet('/api/auth/status', _handleAuthStatus);
    apiPost('/api/auth/bootstrap', _handleBootstrap);
    apiPost('/api/auth/login', _handleLogin);
    apiGet('/api/auth/me', _handleMe);
    apiPost('/api/auth/change-password', _handleChangePassword);
    apiPost('/api/auth/logout', _handleLogout);
    // Staff / Users (super_admin)
    apiGet('/api/users', _handleListUsers);
    apiPost('/api/users', _handleCreateUser);
    apiPut('/api/users/:username/password', _handleResetUserPassword);
    apiPatch('/api/users/:username/active', _handleSetUserActive);
    // Device Serial Management (replaces Web Serial)
    apiGet('/api/device/ports', _handleListPorts);
    apiGet('/api/device/status', _handleDeviceStatus);
    apiPost('/api/device/connect', _handleDeviceConnect);
    apiPost('/api/device/pair', _handleDevicePair);
    apiPost('/api/device/disconnect', _handleDeviceDisconnect);
    apiPost('/api/device/bench', _handleDeviceBench);
    apiPost('/api/device/start', _handleDeviceStart);
    apiPost('/api/device/wipe', _handleDeviceWipe);
    apiGet('/api/device/devices', _handleListPairedDevices);
    apiDelete('/api/device/devices/:deviceId', _handleRevokePairedDevice);
    apiGet('/api/device/ws', _handleDeviceWebSocket);
    // Stations & Candidates
    apiGet('/api/stations', _handleListStations);
    apiPost('/api/stations', _handleCreateStation);
    apiGet('/api/stations/:sid', _handleStationDetail);
    apiPut('/api/stations/:sid/reuse-delay', _handleSetReuseDelay);
    apiPost('/api/stations/:sid/lock', _handleManualLock);
    apiPost('/api/stations/:sid/unlock', _handleUnlockStation);
    apiGet('/api/stations/:sid/history', _handleStationHistory);
    apiPut('/api/stations/:sid/candidates', _handleSetCandidates);
    // Voters & Server-Side Biometric Enrollment
    apiGet('/api/stations/:sid/voters', _handleListVoters);
    apiPost('/api/stations/:sid/enroll', _handleEnrollVoter);
    apiDelete('/api/stations/:sid/voters/:ref', _handleDeleteVoter);
    // Device Load & Result Collection
    apiPost('/api/stations/:sid/device-load', _handleLoadStationToDevice);
    apiPost(
      '/api/stations/:sid/device-collect-result',
      _handleCollectResultFromDevice,
    );
    apiPost('/api/stations/:sid/result', _handleSubmitResult);
    apiGet('/api/stations/:sid/result', _handleLatestResult);
    // Analytics, Logs & Tamper-Evident Audit Chain
    apiGet('/api/analytics', _handleAnalytics);
    apiGet('/api/device-logs', _handleReadDeviceLogs);
    apiGet('/api/audit', _handleReadAudit);
    apiGet('/api/audit/verify', _handleVerifyAudit);

    for (final path in apiPaths) {
      app.options(path, (_) => Response.noContent());
    }

    app.fallback = (_) => _jsonResponse(404, {
      'detail':
          'The requested endpoint was not found on the Bio-Vote server.',
      'solutions': [
        'Verify the server URL points to your running Bio-Vote server.',
        'Ensure you are running the latest version of Bio-Vote.',
      ],
    });

    return app;
  }

  Middleware _securityAndErrorMiddleware() =>
      (inner) => (req) async {
        Response applyHeaders(Response response) {
          final isApi = req.url.path.startsWith('/api/');
          final origin = _header(req, 'origin');
          const csp =
              "default-src 'self'; script-src 'self'; style-src 'self'; "
              "img-src 'self' data:; "
              "connect-src 'self' http://127.0.0.1:* http://localhost:* "
              'ws://127.0.0.1:* ws://localhost:* ws: wss:; '
              "frame-ancestors 'none'; base-uri 'self'";
          final nextHeaders = response.headers.transform((h) {
            h['X-Content-Type-Options'] = ['nosniff'];
            h['X-Frame-Options'] = ['DENY'];
            h['Referrer-Policy'] = ['no-referrer'];
            h['Permissions-Policy'] = ['serial=(), camera=(), microphone=()'];
            h['Content-Security-Policy'] = [csp];
            if (isApi) {
              h['Cache-Control'] = ['no-store, no-cache, must-revalidate'];
              h['Access-Control-Allow-Origin'] = [
                if (origin != null && origin.isNotEmpty && origin != 'null')
                  origin
                else
                  '*',
              ];
              h['Vary'] = ['Origin'];
              h['Access-Control-Allow-Methods'] = [
                'GET, POST, PUT, PATCH, DELETE, OPTIONS',
              ];
              h['Access-Control-Allow-Headers'] = [
                'Content-Type, X-Session-Token, X-Admin-Token',
              ];
              h['Access-Control-Max-Age'] = ['86400'];
              if (_header(req, 'access-control-request-private-network') ==
                  'true') {
                h['Access-Control-Allow-Private-Network'] = ['true'];
              }
            }
          });
          return response.copyWith(headers: nextHeaders);
        }

        try {
          final result = await inner(req);
          if (result is Response) {
            return applyHeaders(result);
          }
          return result;
        } on ApiHttpException catch (e) {
          return applyHeaders(
            _jsonResponse(e.statusCode, {'detail': e.detail}),
          );
        } on FormatException catch (e) {
          return applyHeaders(
            _jsonResponse(422, {
              'detail':
                  'Invalid request format: ${e.message}. '
                  'Check your input values and try again.',
              'reason': e.message,
              'solutions': [
                'Verify all required fields use valid formats.',
                'Ensure the request body is valid JSON.',
              ],
            }),
          );
        } on Object catch (e, st) {
          _log.severe(
            'Unhandled server error on ${req.method} ${req.url.path}',
            e,
            st,
          );
          final described = _describeUnhandledError(e);
          return applyHeaders(
            _jsonResponse(described.statusCode, {
              'detail': described.detail,
              'reason': described.reason,
              'solutions': described.solutions,
            }),
          );
        }
      };

  static String _sanitizeErrorMessage(String raw) =>
      raw.replaceAll(RegExp('[0-9a-fA-F]{48,}'), '<REDACTED_HEX>');

  static ({
    int statusCode,
    String detail,
    String reason,
    List<String> solutions,
  })
  _describeUnhandledError(Object error) {
    final clean = _sanitizeErrorMessage(error.toString());
    final lower = clean.toLowerCase();

    if (error is TimeoutException || lower.contains('timeout')) {
      final reason = 'The hardware or serial operation timed out ($clean).';
      final solutions = <String>[
        if (lower.contains('pairing'))
          'Press Button 1 (GPIO 6) on the ESP32-S3 within 30s of starting '
              'pairing.'
        else if (lower.contains('enroll') || lower.contains('bench'))
          'Place and lift the finger promptly when prompted by the sensor.'
        else
          'Check that the USB cable is firmly connected to the UART port.',
        'If unresponsive, Disconnect, press Reset on the ESP32-S3, and retry.',
      ];
      return (
        statusCode: 504,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (error is SecurityVerificationException ||
        lower.contains('mac verification') ||
        lower.contains('authentication proof') ||
        lower.contains('replay or sequence') ||
        lower.contains('rejected unencrypted')) {
      final reason =
          'Secure device communication failed verification ($clean).';
      const solutions = [
        'Click Disconnect and Connect again for a fresh encrypted session.',
        'Confirm this device was paired with this server and not wiped.',
        'If reflashed, revoke the old pairing in Paired Devices and re-pair.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('jaguar') || lower.contains('system logs')) {
      const reason =
          'The selected serial port is printing ESP32/Jaguar logs instead of '
          'Bio-Vote protocol replies.';
      const solutions = [
        'Plug into the ESP32-S3 "UART" Type-C port (GPIO 43/44), not "USB".',
        'Select the correct COM port from the dropdown and click Refresh.',
        'Verify Bio-Vote firmware (main.toit) is installed and running.',
      ];
      return (
        statusCode: 502,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('scans_differ')) {
      const reason =
          'The two enrolment fingerprint scans did not match closely enough.';
      const solutions = [
        'Press the center of the finger flat on the sensor for both scans.',
        'Avoid twisting or sliding between scans, then repeat enrolment.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('verify_failed')) {
      final reason =
          'The verification scan did not reach the minimum match score '
          '($clean).';
      const solutions = [
        'Clean the sensor window and press the full pad of the finger firmly.',
        'If the finger is dry, lightly warm/moisten it and repeat enrolment.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('enrolment failed') &&
        (lower.contains('scan1') ||
            lower.contains('scan2') ||
            lower.contains('verify_scan'))) {
      final reason = 'Fingerprint capture did not complete ($clean).';
      const solutions = [
        'Place the finger firmly on the R307 prism within 15s when prompted.',
        'Keep the finger steady for ~1 second until the step advances.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('sensor_not_ready') ||
        lower.contains('sensor error')) {
      const reason =
          'The R307 optical fingerprint sensor is not ready or failed to '
          'initialize.';
      const solutions = [
        'Verify 5V power and TX/RX wiring (GPIO 17/18) on the R307 module.',
        'Press Reset on the ESP32-S3, then click Disconnect and Connect again.',
      ];
      return (
        statusCode: 502,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('busy_voting')) {
      const reason =
          'The device is currently in VOTING mode and blocks enrolment, '
          'loading, or wiping.';
      const solutions = [
        'Go to Results -> Close & Fetch Result to close voting first.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('closed_wipe_first')) {
      const reason =
          'The device is in CLOSED state and holds previous cycle data.';
      const solutions = [
        'Collect the station result under Results if not already collected.',
        'Open Device & Polling -> Paired Devices and click Wipe Device.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('vault_corrupt')) {
      const reason =
          'The ESP32-S3 flash storage reported a data integrity issue '
          '(VAULT CORRUPT).';
      const solutions = [
        'Open Device & Polling -> Paired Devices and click Wipe Device.',
        'After wiping, reload the station onto the device.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('not_provisioned')) {
      const reason =
          'The device has not been loaded with a polling station yet.';
      const solutions = [
        'Complete Step 2 (Load to Device) in Device & Polling before starting.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('already_paired')) {
      const reason = 'This device is already paired to a host.';
      const solutions = [
        'Click Connect instead of Pair Device if paired to this server.',
        'If paired elsewhere, erase device flash before pairing again.',
      ];
      return (
        statusCode: 409,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('serial') ||
        lower.contains('ping') ||
        lower.contains('win32 error') ||
        lower.contains('failed to open') ||
        lower.contains('device ') ||
        error is StateError) {
      final reason = 'Device or serial communication error: $clean';
      const solutions = [
        'Check the ESP32-S3 USB-UART cable and selected COM port.',
        'Close any other serial tool (such as jag monitor) using the port.',
        'Click Refresh, press Reset on the ESP32-S3 if needed, and retry.',
      ];
      return (
        statusCode: 502,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (lower.contains('sqlite') || lower.contains('database')) {
      final reason = 'Local SQLite database error: $clean';
      const solutions = [
        'Ensure only one Bio-Vote server uses .data/bio_vote.db.',
        'Check disk space and write permissions on the .data/ folder.',
      ];
      return (
        statusCode: 500,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    if (error is FileSystemException) {
      final reason =
          'Server file access failed: ${error.message} '
          '(${error.path ?? '.data'}).';
      const solutions = [
        'Verify .data/ and web/ exist and are accessible to the server.',
        'Ensure .data/master.key is not locked or corrupted.',
      ];
      return (
        statusCode: 500,
        detail: '$reason Solution: ${solutions.join(' ')}',
        reason: reason,
        solutions: solutions,
      );
    }

    final reason = 'Unexpected server error (${error.runtimeType}): $clean';
    const solutions = [
      'Check the local server terminal output for details.',
      'Verify the local server is running, reconnect the device, and retry.',
    ];
    return (
      statusCode: 500,
      detail: '$reason Solution: ${solutions.join(' ')}',
      reason: reason,
      solutions: solutions,
    );
  }

  // ---------------- Auth Handlers ----------------

  Future<Response> _handleAuthStatus(Request req) async {
    final rows = await (db.select(db.users)..limit(1)).get();
    final setupRequired = rows.isEmpty;
    return _jsonResponse(200, {
      'setup_required': setupRequired,
      'setup_token_required': setupRequired && !_isLoopbackRequest(req),
      'session_hours': Rbac.sessionHours,
    });
  }

  Future<Response> _handleBootstrap(Request req) async {
    final existingBefore = await (db.select(db.users)..limit(1)).get();
    if (existingBefore.isNotEmpty) {
      _clearAdminToken();
      throw const ApiHttpException(
        409,
        'Initial administrator setup has already been completed.',
      );
    }

    if (!_isLoopbackRequest(req)) {
      final suppliedToken = _header(req, 'x-admin-token');
      final expectedToken = _adminToken;
      if (expectedToken == null ||
          suppliedToken == null ||
          !EvmCrypto.constantTimeEquals(
            utf8.encode(suppliedToken),
            utf8.encode(expectedToken),
          )) {
        throw const ApiHttpException(
          401,
          'The initial setup token is incorrect. '
          'Read .data/admin_token.txt on the server.',
        );
      }
    }

    final body = await _readJsonBody(req);
    final username = _validateUsername(body['username']);
    final password = _validateNewPassword(body['password']);
    final phc = passwordHasher.hashPassword(password);
    final now = _nowIso();

    late String sessionToken;
    await db.rawSqlite.writeTransaction((tx) async {
      final existing = await tx.getAll('SELECT username FROM users LIMIT 1');
      if (existing.isNotEmpty) {
        throw const ApiHttpException(
          409,
          'Initial administrator setup has already been completed.',
        );
      }
      await tx.execute(
        'INSERT INTO users (username, password_phc, role, is_active, '
        'created_at, updated_at) VALUES (?, ?, ?, 1, ?, ?)',
        [username, phc, 'super_admin', now, now],
      );
    });

    _clearAdminToken();
    sessionToken = await _issueSession(username);
    await _audit(
      username,
      'first_super_admin_created',
      'Initial administrator account created',
    );
    final user = await (db.select(
      db.users,
    )..where((t) => t.username.equals(username))).getSingle();
    return _jsonResponse(201, {
      'session_token': sessionToken,
      'user': _publicUser(user),
      'expires_in_hours': Rbac.sessionHours,
    });
  }

  Future<Response> _handleLogin(Request req) async {
    final body = await _readJsonBody(req);
    final username = _validateUsername(body['username']);
    final password = body['password'];
    if (password is! String || password.isEmpty || password.length > 128) {
      throw const ApiHttpException(422, 'Password is required.');
    }

    final rateKey = '${req.connectionInfo.remote.address}:$username';
    final lockedSec = rateLimiter.lockedSecondsRemaining(rateKey);
    if (lockedSec != null) {
      throw ApiHttpException(
        429,
        'Too many failed login attempts. Try again in $lockedSec seconds.',
      );
    }

    final user = await (db.select(
      db.users,
    )..where((t) => t.username.equals(username))).getSingleOrNull();

    // Always run Argon2id check (constant-time defense against enumeration)
    const dummyHash =
        r'$argon2id$v=19$m=256,t=1,p=1$'
        r'AAAAAAAAAAAAAAAAAAAAAA$AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
    final valid = user != null
        ? passwordHasher.verifyPassword(password, user.passwordPhc)
        : passwordHasher.verifyPassword(password, dummyHash);

    if (user == null || !valid || !user.isActive) {
      rateLimiter.recordFailure(rateKey);
      await _audit(
        username,
        'user_login_failed',
        'Invalid credentials or disabled',
      );
      throw const ApiHttpException(
        401,
        'Username or password is incorrect, or the account is disabled.',
      );
    }

    rateLimiter.recordSuccess(rateKey);
    final token = await _issueSession(username);
    await _audit(username, 'user_login', 'Successful login');
    return _jsonResponse(200, {
      'session_token': token,
      'user': _publicUser(user),
      'expires_in_hours': Rbac.sessionHours,
    });
  }

  Future<Response> _handleMe(Request req) async {
    final auth = await _requireUser(req);
    final user = await (db.select(
      db.users,
    )..where((t) => t.username.equals(auth.username))).getSingle();
    return _jsonResponse(200, {
      ..._publicUser(user),
      'permissions': Rbac.permissionsFor(auth.role),
      'is_super_admin': auth.role == 'super_admin',
    });
  }

  Future<Response> _handleChangePassword(Request req) async {
    final auth = await _requireUser(req);
    final body = await _readJsonBody(req);
    final current = body['current_password'];
    final next = _validateNewPassword(body['new_password']);
    if (current is! String || current.isEmpty) {
      throw const ApiHttpException(422, 'Current password is required.');
    }

    final user = await (db.select(
      db.users,
    )..where((t) => t.username.equals(auth.username))).getSingle();
    if (!passwordHasher.verifyPassword(current, user.passwordPhc)) {
      throw const ApiHttpException(401, 'Current password is incorrect.');
    }

    final newPhc = passwordHasher.hashPassword(next);
    final now = _nowIso();
    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE users SET password_phc = ?, updated_at = ? WHERE username = ?',
        [newPhc, now, auth.username],
      );
      await tx.execute(
        'UPDATE auth_sessions SET revoked_at = ? '
        'WHERE username = ? AND revoked_at IS NULL',
        [now, auth.username],
      );
    });

    final newSession = await _issueSession(auth.username);
    await _audit(
      auth.username,
      'user_password_changed',
      'Password changed; previous sessions revoked',
    );
    return _jsonResponse(200, {
      'session_token': newSession,
      'expires_in_hours': Rbac.sessionHours,
    });
  }

  Future<Response> _handleLogout(Request req) async {
    final auth = await _requireUser(req);
    final rawToken = _header(req, 'x-session-token')!;
    final tokenHash = await EvmCrypto.sha256Hex(utf8.encode(rawToken));
    await (db.update(db.authSessions)
          ..where((t) => t.tokenHash.equals(tokenHash) & t.revokedAt.isNull()))
        .write(AuthSessionsCompanion(revokedAt: Value(_nowIso())));
    await _audit(auth.username, 'user_logout', 'Session revoked');
    return _jsonResponse(200, {'ok': true});
  }

  // ---------------- User Management ----------------

  Future<Response> _handleListUsers(Request req) async {
    await _requireSuperAdmin(req);
    final rows = await (db.select(
      db.users,
    )..orderBy([(t) => OrderingTerm.asc(t.username)])).get();
    return _jsonResponse(200, rows.map(_publicUser).toList());
  }

  Future<Response> _handleCreateUser(Request req) async {
    final actor = await _requireSuperAdmin(req);
    final body = await _readJsonBody(req);
    final username = _validateUsername(body['username']);
    final password = _validateNewPassword(body['password']);
    final role = body['role'];
    if (role is! String || !Rbac.rolePermissions.containsKey(role)) {
      throw const ApiHttpException(422, 'Choose a valid authority role.');
    }

    final existing = await (db.select(
      db.users,
    )..where((t) => t.username.equals(username))).getSingleOrNull();
    if (existing != null) {
      throw const ApiHttpException(409, 'That username is already in use.');
    }

    final phc = passwordHasher.hashPassword(password);
    final now = _nowIso();
    await db
        .into(db.users)
        .insert(
          UsersCompanion.insert(
            username: username,
            passwordPhc: phc,
            role: role,
            createdAt: now,
            updatedAt: now,
          ),
        );
    await _audit(
      actor.username,
      'staff_user_created',
      'created=$username role=$role',
    );
    return _jsonResponse(201, {
      'username': username,
      'role': role,
      'role_label': Rbac.roleLabels[role] ?? role,
      'active': true,
    });
  }

  Future<Response> _handleResetUserPassword(Request req) async {
    final actor = await _requireSuperAdmin(req);
    final username = _pathParam(req, #username).toLowerCase();
    final body = await _readJsonBody(req);
    final password = _validateNewPassword(body['password']);

    final target = await (db.select(
      db.users,
    )..where((t) => t.username.equals(username))).getSingleOrNull();
    if (target == null) {
      throw const ApiHttpException(404, 'User not found');
    }

    final phc = passwordHasher.hashPassword(password);
    final now = _nowIso();
    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE users SET password_phc = ?, updated_at = ? WHERE username = ?',
        [phc, now, username],
      );
      await tx.execute(
        'UPDATE auth_sessions SET revoked_at = ? '
        'WHERE username = ? AND revoked_at IS NULL',
        [now, username],
      );
    });
    await _audit(
      actor.username,
      'staff_password_reset',
      'target=$username; all sessions revoked',
    );
    return _jsonResponse(200, {'updated': true, 'sessions_revoked': true});
  }

  Future<Response> _handleSetUserActive(Request req) async {
    final actor = await _requireSuperAdmin(req);
    final username = _pathParam(req, #username).toLowerCase();
    final body = await _readJsonBody(req);
    final active = body['active'];
    if (active is! bool) {
      throw const ApiHttpException(422, 'active must be boolean');
    }

    final target = await (db.select(
      db.users,
    )..where((t) => t.username.equals(username))).getSingleOrNull();
    if (target == null) {
      throw const ApiHttpException(404, 'User not found');
    }
    if (target.role == 'super_admin' && !active) {
      final activeSupers =
          await (db.select(db.users)..where(
                (t) => t.role.equals('super_admin') & t.isActive.equals(true),
              ))
              .get();
      if (activeSupers.length <= 1) {
        throw const ApiHttpException(
          409,
          'You cannot disable the last active Super Administrator.',
        );
      }
    }

    final now = _nowIso();
    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE users SET is_active = ?, updated_at = ? WHERE username = ?',
        [if (active) 1 else 0, now, username],
      );
      if (!active) {
        await tx.execute(
          'UPDATE auth_sessions SET revoked_at = ? '
          'WHERE username = ? AND revoked_at IS NULL',
          [now, username],
        );
      }
    });
    await _audit(
      actor.username,
      'staff_user_status_changed',
      'target=$username active=$active',
    );
    return _jsonResponse(200, {'username': username, 'active': active});
  }

  // ---------------- Device Serial Handlers ----------------

  Future<Response> _handleListPorts(Request req) async {
    await _requirePermission(req, 'device.connect');
    final ports = deviceManager.listPorts();
    return _jsonResponse(200, {'ports': ports.map((p) => p.toJson()).toList()});
  }

  Future<Response> _handleDeviceStatus(Request req) async {
    await _requireUser(req);
    return _jsonResponse(200, deviceManager.statusSnapshot());
  }

  Future<Response> _handleDeviceConnect(Request req) async {
    final actor = await _requirePermission(req, 'device.connect');
    final body = await _readJsonBody(req);
    final port = body['port_name'];
    if (port is! String || port.trim().isEmpty) {
      throw const ApiHttpException(422, 'port_name is required');
    }
    final status = await deviceManager.connect(
      port.trim(),
      actor: actor.username,
    );
    return _jsonResponse(200, status);
  }

  Future<Response> _handleDevicePair(Request req) async {
    final actor = await _requirePermission(req, 'device.pair');
    final body = await _readJsonBody(req);
    final port = body['port_name'];
    if (port is! String || port.trim().isEmpty) {
      throw const ApiHttpException(422, 'port_name is required');
    }
    final customId = body['device_id'] is String
        ? (body['device_id'] as String).trim()
        : null;
    final status = await deviceManager.pairDevice(
      port.trim(),
      actor: actor.username,
      customDeviceId: customId,
    );
    return _jsonResponse(200, status);
  }

  Future<Response> _handleDeviceDisconnect(Request req) async {
    final actor = await _requirePermission(req, 'device.connect');
    final status = await deviceManager.disconnect(actor: actor.username);
    return _jsonResponse(200, status);
  }

  Future<Response> _handleDeviceBench(Request req) async {
    final actor = await _requirePermission(req, 'device.bench');
    final res = await deviceManager.benchmarkDevice(actor: actor.username);
    return _jsonResponse(200, res);
  }

  Future<Response> _handleDeviceStart(Request req) async {
    final actor = await _requirePermission(req, 'device.start');
    final res = await deviceManager.startVoting(actor: actor.username);
    return _jsonResponse(200, res);
  }

  Future<Response> _handleDeviceWipe(Request req) async {
    final actor = await _requirePermission(req, 'device.wipe');
    final res = await deviceManager.wipeDevice(actor: actor.username);
    return _jsonResponse(200, res);
  }

  Future<Response> _handleListPairedDevices(Request req) async {
    await _requirePermission(req, 'device.connect');
    final rows = await (db.select(
      db.pairedDevices,
    )..orderBy([(t) => OrderingTerm.desc(t.pairedAt)])).get();
    return _jsonResponse(
      200,
      rows
          .map(
            (r) => {
              'device_id': r.deviceId,
              'paired_at': r.pairedAt,
              'paired_by': r.pairedBy,
              'last_seen_at': r.lastSeenAt,
              'last_port': r.lastPort,
              'revoked': r.isRevoked,
            },
          )
          .toList(),
    );
  }

  Future<Response> _handleRevokePairedDevice(Request req) async {
    final actor = await _requireSuperAdmin(req);
    final deviceId = _pathParam(req, #deviceId);
    final updated =
        await (db.update(db.pairedDevices)
              ..where((t) => t.deviceId.equals(deviceId)))
            .write(const PairedDevicesCompanion(isRevoked: Value(true)));
    if (updated == 0) {
      throw const ApiHttpException(404, 'Device not found');
    }
    await _audit(actor.username, 'device_revoked', 'device=$deviceId');
    return _jsonResponse(200, {'device_id': deviceId, 'revoked': true});
  }

  FutureOr<Result> _handleDeviceWebSocket(Request req) async {
    final token = req.url.queryParameters['token'];
    if (token == null || token.isEmpty) {
      throw const ApiHttpException(401, 'Missing session token');
    }
    await _authenticateToken(token);

    return WebSocketUpgrade((webSocket) async {
      webSocket.sendText(
        jsonEncode({'type': 'status', ...deviceManager.statusSnapshot()}),
      );
      final sub = deviceManager.eventStream.listen((event) {
        try {
          webSocket.sendText(jsonEncode(event));
        } on Object catch (_) {}
      });
      try {
        await for (final _ in webSocket.events) {
          // Read to keep socket open until client closes
        }
      } finally {
        await sub.cancel();
      }
    });
  }

  // ---------------- Stations & Candidates ----------------

  Future<Response> _handleListStations(Request req) async {
    await _requirePermission(req, 'stations.read');
    final rows = await (db.select(
      db.stations,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    final out = <Map<String, Object?>>[];
    for (final s in rows) {
      final voters = await (db.select(
        db.voters,
      )..where((t) => t.stationId.equals(s.stationId))).get();
      out.add({
        'station_id': s.stationId,
        'name': s.name,
        'status': s.status,
        'voters': voters.length,
        ..._stationReuseState(s),
      });
    }
    return _jsonResponse(200, out);
  }

  Future<Response> _handleCreateStation(Request req) async {
    final actor = await _requirePermission(req, 'stations.manage');
    final body = await _readJsonBody(req);
    final sid = body['station_id'];
    final name = body['name'];
    if (sid is! String || !EvmLimits.stationIdRegex.hasMatch(sid)) {
      throw const ApiHttpException(
        422,
        'Station id must be 1 to 15 characters: letters, digits, _ or -',
      );
    }
    if (name is! String || name.trim().isEmpty || name.trim().length > 80) {
      throw const ApiHttpException(
        422,
        'Station name must be 1..80 characters',
      );
    }

    final existing = await (db.select(
      db.stations,
    )..where((t) => t.stationId.equals(sid))).getSingleOrNull();
    if (existing != null) {
      throw const ApiHttpException(
        409,
        'A station with this id already exists',
      );
    }

    final stationKey = EvmCrypto.randomBytes(32);
    final keyEnc = await vault.sealStationKey(
      stationKey,
      stationId: sid,
      cycleNo: 1,
    );
    final now = _nowIso();

    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO stations(station_id, name, key_enc, created_at) '
        'VALUES (?, ?, ?, ?)',
        [sid, name.trim(), keyEnc, now],
      );
      await tx.execute(
        'INSERT INTO station_cycles(station_id, cycle_no, opened_at, status, '
        "reuse_delay_minutes, key_enc) VALUES (?, 1, ?, 'draft', 60, ?)",
        [sid, now, keyEnc],
      );
    });
    await _audit(actor.username, 'station_created', sid);
    return _jsonResponse(201, {
      'station_id': sid,
      'name': name.trim(),
      'status': 'draft',
      'voters': 0,
    });
  }

  Future<Response> _handleStationDetail(Request req) async {
    await _requirePermission(req, 'stations.read');
    final sid = _pathParam(req, #sid);
    final s = await _getStation(sid);
    final voters = await (db.select(
      db.voters,
    )..where((t) => t.stationId.equals(sid))).get();
    final cands = await _candidatesOf(sid);
    return _jsonResponse(200, {
      'station_id': sid,
      'name': s.name,
      'status': s.status,
      'voters': voters.length,
      'candidates': cands,
      'max_voters': EvmLimits.maxVotersPerStation,
      ..._stationReuseState(s),
    });
  }

  Future<Response> _handleSetReuseDelay(Request req) async {
    final actor = await _requirePermission(req, 'stations.manage');
    final sid = _pathParam(req, #sid);
    final body = await _readJsonBody(req);
    final minutes = body['minutes'];
    if (minutes is! int || minutes < 1 || minutes > 10080) {
      throw const ApiHttpException(422, 'minutes must be between 1 and 10080');
    }

    final s = await _getStation(sid);
    _assertStationEditable(s);
    if (s.status != 'draft') {
      throw const ApiHttpException(
        409,
        'Set the reuse delay before loading the station onto the device.',
      );
    }

    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE stations SET reuse_delay_minutes = ? WHERE station_id = ?',
        [minutes, sid],
      );
      await tx.execute(
        'UPDATE station_cycles SET reuse_delay_minutes = ? '
        'WHERE station_id = ? AND cycle_no = ?',
        [minutes, sid, s.cycleNo],
      );
    });
    await _audit(
      actor.username,
      'station_reuse_delay_set',
      '$sid cycle=${s.cycleNo} minutes=$minutes',
    );
    return _jsonResponse(200, {'minutes': minutes});
  }

  Future<Response> _handleManualLock(Request req) async {
    final actor = await _requirePermission(req, 'stations.lock');
    final sid = _pathParam(req, #sid);
    final body = await _readJsonBody(req);
    final locked = body['locked'];
    if (locked is! bool) {
      throw const ApiHttpException(422, 'locked must be boolean');
    }

    final s = await _getStation(sid);
    if (s.status == 'result_received') {
      throw const ApiHttpException(
        409,
        'A completed station can only be unlocked after its waiting period.',
      );
    }

    await (db.update(db.stations)..where((t) => t.stationId.equals(sid))).write(
      StationsCompanion(manualLock: Value(locked)),
    );
    await _audit(
      actor.username,
      locked ? 'station_manually_locked' : 'station_manually_unlocked',
      '$sid cycle=${s.cycleNo}',
    );
    return _jsonResponse(200, {'manual_locked': locked, 'is_locked': locked});
  }

  Future<Response> _handleUnlockStation(Request req) async {
    final actor = await _requirePermission(req, 'stations.unlock');
    final sid = _pathParam(req, #sid);

    late int oldCycle;
    late int newCycle;
    late int archivedVoterCount;

    await db.rawSqlite.writeTransaction((tx) async {
      final stRows = await tx.getAll(
        'SELECT * FROM stations WHERE station_id = ?',
        [sid],
      );
      if (stRows.isEmpty) {
        throw ApiHttpException(404, "Station '$sid' not found");
      }
      final st = stRows.first;
      if (st['status'] != 'result_received') {
        throw const ApiHttpException(
          409,
          'Only a station with a verified result can be reopened for reuse.',
        );
      }
      final unlockAtStr = st['unlock_at'] as String?;
      if (!_isTimeReached(unlockAtStr)) {
        throw ApiHttpException(
          423,
          'Station remains locked until $unlockAtStr.',
        );
      }

      oldCycle = st['cycle_no'] as int;
      newCycle = oldCycle + 1;
      final stamp = _nowIso();

      final voters = await tx.getAll(
        'SELECT * FROM voters WHERE station_id = ? ORDER BY ref',
        [sid],
      );
      archivedVoterCount = voters.length;
      final cands = await tx.getAll(
        'SELECT * FROM candidates WHERE station_id = ? ORDER BY position',
        [sid],
      );
      final resRows = await tx.getAll(
        'SELECT id FROM results WHERE station_id = ? AND cycle_no = ? '
        'AND verified = 1 ORDER BY id DESC LIMIT 1',
        [sid, oldCycle],
      );
      final resultId = resRows.isEmpty ? null : resRows.first['id'] as int;

      for (final v in voters) {
        await tx.execute(
          'INSERT OR REPLACE INTO archived_voters (station_id, cycle_no, '
          'ref, name, voter_id, dob, gender, template_enc, enrolled_at, '
          'archived_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            sid,
            oldCycle,
            v['ref'],
            v['name'],
            v['voter_id'],
            v['dob'],
            v['gender'],
            v['template_enc'],
            v['enrolled_at'],
            stamp,
          ],
        );
      }
      for (final c in cands) {
        await tx.execute(
          'INSERT OR REPLACE INTO archived_candidates (station_id, cycle_no, '
          'position, name) VALUES (?, ?, ?, ?)',
          [sid, oldCycle, c['position'], c['name']],
        );
      }
      await tx.execute(
        "UPDATE station_cycles SET status = 'archived', archived_at = ?, "
        'result_id = ? WHERE station_id = ? AND cycle_no = ?',
        [stamp, resultId, sid, oldCycle],
      );

      final newKey = EvmCrypto.randomBytes(32);
      final newKeyEnc = await vault.sealStationKey(
        newKey,
        stationId: sid,
        cycleNo: newCycle,
      );
      final delay = st['reuse_delay_minutes'] as int;

      await tx.execute(
        "UPDATE stations SET status = 'draft', loaded_at = NULL, "
        'locked_at = NULL, unlock_at = NULL, manual_lock = 0, cycle_no = ?, '
        'key_enc = ? WHERE station_id = ?',
        [newCycle, newKeyEnc, sid],
      );
      await tx.execute(
        'INSERT INTO station_cycles(station_id, cycle_no, opened_at, status, '
        'registered_count, candidate_names, reuse_delay_minutes, key_enc) '
        "VALUES (?, ?, ?, 'draft', ?, ?, ?, ?)",
        [
          sid,
          newCycle,
          stamp,
          archivedVoterCount,
          jsonEncode(cands.map((c) => c['name']).toList()),
          delay,
          newKeyEnc,
        ],
      );
    });

    await _audit(
      actor.username,
      'station_reopened_for_reuse',
      '$sid archived_cycle=$oldCycle new_cycle=$newCycle '
          'preserved_voters=$archivedVoterCount',
    );
    return _jsonResponse(200, {
      'station_id': sid,
      'archived_cycle': oldCycle,
      'cycle_no': newCycle,
      'status': 'draft',
      'archived_voters': archivedVoterCount,
    });
  }

  Future<Response> _handleStationHistory(Request req) async {
    await _requirePermission(req, 'results.read');
    final sid = _pathParam(req, #sid);
    await _getStation(sid);
    final rows = await db.rawSqlite.getAll(
      'SELECT sc.cycle_no, sc.opened_at, sc.completed_at, sc.archived_at, '
      'sc.status, sc.registered_count, sc.candidate_names, '
      'sc.reuse_delay_minutes, sc.result_id, r.voted, r.tallies, r.verified '
      'FROM station_cycles sc LEFT JOIN results r ON r.id = sc.result_id '
      'WHERE sc.station_id = ? ORDER BY sc.cycle_no DESC',
      [sid],
    );
    return _jsonResponse(
      200,
      rows
          .map(
            (r) => {
              'cycle_no': r['cycle_no'],
              'opened_at': r['opened_at'],
              'completed_at': r['completed_at'],
              'archived_at': r['archived_at'],
              'status': r['status'],
              'registered_count': r['registered_count'],
              'candidate_names': jsonDecode(
                (r['candidate_names'] as String?) ?? '[]',
              ),
              'reuse_delay_minutes': r['reuse_delay_minutes'],
              'result_id': r['result_id'],
              'voted': r['voted'],
              'tallies': jsonDecode((r['tallies'] as String?) ?? '[]'),
              'verified': (r['verified'] as int?) == 1,
            },
          )
          .toList(),
    );
  }

  Future<Response> _handleSetCandidates(Request req) async {
    final actor = await _requirePermission(req, 'candidates.manage');
    final sid = _pathParam(req, #sid);
    final body = await _readJsonBody(req);
    final rawNames = body['names'];
    if (rawNames is! List ||
        rawNames.length < EvmLimits.minCandidates ||
        rawNames.length > EvmLimits.maxCandidates) {
      throw const ApiHttpException(
        422,
        '2 or 3 candidates required (the device has 3 buttons).',
      );
    }
    final cleanNames = <String>[];
    for (final n in rawNames) {
      if (n is! String) {
        throw const ApiHttpException(422, 'Candidate name must be a string');
      }
      final valid = EvmLimits.validateCandidateName(n);
      if (valid == null) {
        throw const ApiHttpException(
          422,
          'Each candidate name must be 1..19 printable ASCII characters '
          "without '|'.",
        );
      }
      cleanNames.add(valid);
    }

    final s = await _getStation(sid);
    _assertStationEditable(s);

    await db.rawSqlite.writeTransaction((tx) async {
      await tx.execute('DELETE FROM candidates WHERE station_id = ?', [sid]);
      for (var i = 0; i < cleanNames.length; i++) {
        await tx.execute(
          'INSERT INTO candidates(station_id, position, name) VALUES (?, ?, ?)',
          [sid, i + 1, cleanNames[i]],
        );
      }
      if (s.status == 'loaded') {
        await tx.execute(
          "UPDATE stations SET status = 'draft' WHERE station_id = ?",
          [sid],
        );
      }
      await tx.execute(
        "UPDATE station_cycles SET candidate_names = ?, status = 'draft' "
        'WHERE station_id = ? AND cycle_no = ?',
        [jsonEncode(cleanNames), sid, s.cycleNo],
      );
    });

    await _audit(actor.username, 'candidates_set', sid);
    return _jsonResponse(200, {'candidates': cleanNames});
  }

  // ---------------- Voters & Device Operations ----------------

  Future<Response> _handleListVoters(Request req) async {
    await _requirePermission(req, 'voters.read');
    final sid = _pathParam(req, #sid);
    await _getStation(sid);
    final rows =
        await (db.select(db.voters)
              ..where((t) => t.stationId.equals(sid))
              ..orderBy([(t) => OrderingTerm.asc(t.ref)]))
            .get();
    return _jsonResponse(
      200,
      rows
          .map(
            (v) => {
              'ref': v.ref,
              'name': v.name,
              'voter_id': v.voterId,
              'dob': v.dob,
              'gender': v.gender,
              'enrolled_at': v.enrolledAt,
            },
          )
          .toList(),
    );
  }

  Future<Response> _handleEnrollVoter(Request req) async {
    final actor = await _requirePermission(req, 'voters.enroll');
    final sid = _pathParam(req, #sid);
    final body = await _readJsonBody(req);
    final name = body['name'];
    final voterId = body['voter_id'];
    if (name is! String || name.trim().isEmpty || name.trim().length > 80) {
      throw const ApiHttpException(422, 'Voter name must be 1..80 characters.');
    }
    if (voterId is! String ||
        !EvmLimits.voterIdRegex.hasMatch(voterId.trim())) {
      throw const ApiHttpException(
        422,
        'Voter ID must match [A-Za-z0-9/_-]{1,30}.',
      );
    }
    final dob = body['dob'] is String && (body['dob'] as String).isNotEmpty
        ? (body['dob'] as String)
        : null;
    final gender =
        body['gender'] is String && (body['gender'] as String).isNotEmpty
        ? (body['gender'] as String)
        : null;

    final saved = await deviceManager.enrollAndSaveVoter(
      stationId: sid,
      name: name,
      voterId: voterId,
      dob: dob,
      gender: gender,
      actor: actor.username,
    );
    return _jsonResponse(201, saved);
  }

  Future<Response> _handleDeleteVoter(Request req) async {
    final actor = await _requirePermission(req, 'voters.manage');
    final sid = _pathParam(req, #sid);
    final ref = _pathParam(req, #ref);
    final s = await _getStation(sid);
    _assertStationEditable(s);

    var deleted = 0;
    await db.rawSqlite.writeTransaction((tx) async {
      final existing = await tx.getAll(
        'SELECT ref FROM voters WHERE station_id = ? AND ref = ?',
        [sid, ref],
      );
      if (existing.isEmpty) {
        throw const ApiHttpException(404, 'Voter not found');
      }
      await tx.execute('DELETE FROM voters WHERE station_id = ? AND ref = ?', [
        sid,
        ref,
      ]);
      deleted = 1;
      await tx.execute(
        'UPDATE biometric_registry_meta SET revision = revision + 1 '
        'WHERE singleton = 1',
      );
      if (s.status == 'loaded') {
        await tx.execute(
          "UPDATE stations SET status = 'draft' WHERE station_id = ?",
          [sid],
        );
      }
      final remRows = await tx.get(
        'SELECT COUNT(*) AS c FROM voters WHERE station_id = ?',
        [sid],
      );
      await tx.execute(
        "UPDATE station_cycles SET registered_count = ?, status = 'draft' "
        'WHERE station_id = ? AND cycle_no = ?',
        [remRows['c'], sid, s.cycleNo],
      );
    });

    if (deleted == 0) throw const ApiHttpException(404, 'Voter not found');
    await _audit(actor.username, 'voter_deleted', '$sid/$ref');
    return _jsonResponse(200, {'deleted': ref});
  }

  Future<Response> _handleLoadStationToDevice(Request req) async {
    final actor = await _requirePermission(req, 'device.load');
    final sid = _pathParam(req, #sid);
    final res = await deviceManager.loadStationToDevice(
      stationId: sid,
      actor: actor.username,
    );
    return _jsonResponse(200, res);
  }

  Future<Response> _handleCollectResultFromDevice(Request req) async {
    final actor = await _requirePermission(req, 'results.submit');
    final sid = _pathParam(req, #sid);
    final res = await deviceManager.closeAndCollectResult(
      stationId: sid,
      actor: actor.username,
    );
    return _jsonResponse(200, res);
  }

  Future<Response> _handleSubmitResult(Request req) async {
    final actor = await _requirePermission(req, 'results.submit');
    final sid = _pathParam(req, #sid);
    final body = await _readJsonBody(req);
    final line = body['line'];
    if (line is! String || line.isEmpty || line.length > 4000) {
      throw const ApiHttpException(422, 'line is required (max 4000 chars)');
    }
    final res = await deviceManager.verifyAndStoreResultLine(
      stationId: sid,
      rawLine: line,
      actor: actor.username,
    );
    return _jsonResponse(200, res);
  }

  Future<Response> _handleLatestResult(Request req) async {
    await _requirePermission(req, 'results.read');
    final sid = _pathParam(req, #sid);
    final station = await _getStation(sid);
    final row =
        await (db.select(db.results)
              ..where(
                (t) =>
                    t.stationId.equals(sid) & t.cycleNo.equals(station.cycleNo),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw const ApiHttpException(404, 'No result received yet');
    }
    final names = (jsonDecode(row.candidateNames) as List<dynamic>)
        .cast<String>();
    final tallies = (jsonDecode(row.tallies) as List<dynamic>).cast<int>();
    return _jsonResponse(200, {
      'station_id': sid,
      'cycle_no': row.cycleNo,
      'received_at': row.receivedAt,
      'verified': row.verified,
      'issues': jsonDecode(row.issues),
      'voted': row.voted,
      'voters_total': row.registeredCount,
      'tallies': [
        for (var i = 0; i < tallies.length; i++)
          {
            'position': i + 1,
            'name': i < names.length ? names[i] : 'Candidate ${i + 1}',
            'votes': tallies[i],
          },
      ],
    });
  }

  // ---------------- Analytics, Logs & Audit ----------------

  Future<Response> _handleAnalytics(Request req) async {
    final actor = await _requirePermission(req, 'analytics.read');
    final stations =
        await (db.select(db.stations)..orderBy([
              (t) => OrderingTerm.asc(t.createdAt),
              (t) => OrderingTerm.asc(t.stationId),
            ]))
            .get();

    final stationsOut = <Map<String, Object?>>[];
    final candidateTotals = <String, int>{};
    final candidateByStation = <Map<String, Object?>>[];
    var totalRegistered = 0;
    var totalVoted = 0;
    var totalNotVoted = 0;
    var reportedRegistered = 0;
    var pendingResultVoters = 0;
    var completedStations = 0;

    for (final station in stations) {
      final sid = station.stationId;
      final voterCount = (await (db.select(
        db.voters,
      )..where((t) => t.stationId.equals(sid))).get()).length;
      totalRegistered += voterCount;

      final result =
          await (db.select(db.results)
                ..where(
                  (t) =>
                      t.stationId.equals(sid) &
                      t.cycleNo.equals(station.cycleNo) &
                      t.verified.equals(true),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.id)])
                ..limit(1))
              .getSingleOrNull();

      var registered = voterCount;
      int? voted;
      int? notVoted;
      double? turnout;
      String? receivedAt;
      late String statusLabel;

      if (result != null) {
        registered = result.registeredCount > 0
            ? result.registeredCount
            : voterCount;
        voted = result.voted;
        notVoted = registered > voted ? registered - voted : 0;
        turnout = registered > 0
            ? double.parse(((voted / registered) * 100).toStringAsFixed(1))
            : 0.0;
        statusLabel = 'Completed — verified result received';
        completedStations++;
        reportedRegistered += registered;
        totalVoted += voted;
        totalNotVoted += notVoted;
        receivedAt = result.receivedAt;

        final names = (jsonDecode(result.candidateNames) as List<dynamic>)
            .cast<String>();
        final tallies = (jsonDecode(result.tallies) as List<dynamic>)
            .cast<int>();
        final items = <Map<String, Object?>>[];
        for (var i = 0; i < tallies.length; i++) {
          final candName = i < names.length ? names[i] : 'Candidate ${i + 1}';
          final votes = tallies[i];
          items.add({'name': candName, 'votes': votes});
          candidateTotals[candName] = (candidateTotals[candName] ?? 0) + votes;
        }
        candidateByStation.add({'station_id': sid, 'items': items});
      } else {
        candidateByStation.add({'station_id': sid, 'items': <Object>[]});
        if (station.status == 'loaded') {
          statusLabel = 'Loaded — awaiting verified result';
        } else if (station.status == 'result_received') {
          statusLabel = 'Needs result verification';
        } else {
          statusLabel = 'Not loaded';
        }
        pendingResultVoters += registered;
      }

      stationsOut.add({
        'station_id': sid,
        'name': station.name,
        'status': station.status,
        'status_label': statusLabel,
        'registered': registered,
        'voted': voted,
        'not_voted': notVoted,
        'turnout_percent': turnout,
        'result_received_at': receivedAt,
        'has_verified_result': result != null,
        ..._stationReuseState(station),
      });
    }

    final sortedCands = candidateTotals.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0
            ? cmp
            : a.key.toLowerCase().compareTo(b.key.toLowerCase());
      });

    await _audit(
      actor.username,
      'analytics_viewed',
      'stations=${stationsOut.length} completed=$completedStations',
    );

    return _jsonResponse(200, {
      'generated_at': _nowIso(),
      'totals': {
        'stations': stationsOut.length,
        'completed_stations': completedStations,
        'pending_stations': stationsOut.length - completedStations,
        'registered_all_stations': totalRegistered,
        'reported_registered': reportedRegistered,
        'voted_verified': totalVoted,
        'not_voted_verified': totalNotVoted,
        'pending_result_voters': pendingResultVoters,
        'turnout_percent_verified': reportedRegistered > 0
            ? double.parse(
                ((totalVoted / reportedRegistered) * 100).toStringAsFixed(1),
              )
            : null,
      },
      'stations': stationsOut,
      'candidate_totals': [
        for (final e in sortedCands) {'name': e.key, 'votes': e.value},
      ],
      'candidate_by_station': candidateByStation,
    });
  }

  Future<Response> _handleReadDeviceLogs(Request req) async {
    await _requirePermission(req, 'device.logs.read');
    final limitRaw =
        int.tryParse(req.url.queryParameters['limit'] ?? '200') ?? 200;
    final limit = limitRaw.clamp(1, 500);
    final stationId = req.url.queryParameters['station_id'];

    final query = db.select(db.deviceLogs)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(limit);
    if (stationId != null && stationId.isNotEmpty) {
      query.where((t) => t.stationId.equals(stationId));
    }
    final rows = await query.get();
    return _jsonResponse(
      200,
      rows
          .map(
            (r) => {
              'id': r.id,
              'at': r.at,
              'actor': r.actor,
              'station_id': r.stationId,
              'level': r.level,
              'message': r.message,
            },
          )
          .toList(),
    );
  }

  Future<Response> _handleReadAudit(Request req) async {
    await _requirePermission(req, 'audit.read');
    final limitRaw =
        int.tryParse(req.url.queryParameters['limit'] ?? '100') ?? 100;
    final limit = limitRaw.clamp(1, 500);
    final rows =
        await (db.select(db.auditEntries)
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(limit))
            .get();
    return _jsonResponse(
      200,
      rows
          .map(
            (r) => {
              'id': r.id,
              'at': r.at,
              'actor': r.actor,
              'event': r.event,
              'detail': r.detail,
              'entry_hash': r.entryHash,
            },
          )
          .toList(),
    );
  }

  Future<Response> _handleVerifyAudit(Request req) async {
    await _requirePermission(req, 'audit.read');
    final res = await db.verifyAuditChain(vault);
    return _jsonResponse(200, {
      'valid': res.valid,
      'entries_checked': res.count,
      'broken_id': res.brokenId,
      'reason': res.reason,
    });
  }

  // ---------------- Shared Helpers ----------------

  Future<AuthUser> _requireUser(Request req) async {
    final token = _header(req, 'x-session-token');
    if (token == null || token.isEmpty) {
      throw const ApiHttpException(401, 'Please sign in to continue.');
    }
    final user = await _authenticateToken(token);
    return user;
  }

  Future<AuthUser> _authenticateToken(String rawToken) async {
    final tokenHash = await EvmCrypto.sha256Hex(utf8.encode(rawToken));
    final session = await (db.select(
      db.authSessions,
    )..where((t) => t.tokenHash.equals(tokenHash))).getSingleOrNull();
    if (session == null || session.revokedAt != null) {
      throw const ApiHttpException(
        401,
        'Your session is invalid. Please sign in again.',
      );
    }
    if (DateTime.now().toUtc().isAfter(
      DateTime.parse(session.expiresAt).toUtc(),
    )) {
      throw const ApiHttpException(
        401,
        'Your session has expired. Please sign in again.',
      );
    }
    final user = await (db.select(
      db.users,
    )..where((t) => t.username.equals(session.username))).getSingleOrNull();
    if (user == null || !user.isActive) {
      throw const ApiHttpException(
        401,
        'Your session is invalid. Please sign in again.',
      );
    }
    return AuthUser(username: user.username, role: user.role);
  }

  Future<AuthUser> _requirePermission(Request req, String permission) async {
    final user = await _requireUser(req);
    if (!Rbac.hasPermission(user.role, permission)) {
      throw ApiHttpException(
        403,
        'Your ${user.roleLabel} account is not allowed to perform this action.',
      );
    }
    return user;
  }

  Future<AuthUser> _requireSuperAdmin(Request req) async {
    final user = await _requireUser(req);
    if (user.role != 'super_admin') {
      throw const ApiHttpException(
        403,
        'Only the Super Administrator can manage staff accounts.',
      );
    }
    return user;
  }

  Future<String> _issueSession(String username) async {
    final raw = EvmCrypto.randomToken();
    final hash = await EvmCrypto.sha256Hex(utf8.encode(raw));
    final now = DateTime.now().toUtc();
    final expires = now.add(const Duration(hours: Rbac.sessionHours));
    await db
        .into(db.authSessions)
        .insert(
          AuthSessionsCompanion.insert(
            tokenHash: hash,
            username: username,
            createdAt: now.toIso8601String(),
            expiresAt: expires.toIso8601String(),
          ),
        );
    return raw;
  }

  Future<Station> _getStation(String sid) async {
    final s = await (db.select(
      db.stations,
    )..where((t) => t.stationId.equals(sid))).getSingleOrNull();
    if (s == null) {
      throw ApiHttpException(404, "Station '$sid' not found");
    }
    return s;
  }

  Future<List<String>> _candidatesOf(String sid) async {
    final rows =
        await (db.select(db.candidates)
              ..where((t) => t.stationId.equals(sid))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    return rows.map((r) => r.name).toList();
  }

  void _assertStationEditable(Station s) {
    if (s.status == 'result_received') {
      throw const ApiHttpException(
        409,
        'This station is locked after a verified result. '
        'Wait for the unlock time.',
      );
    }
    if (s.manualLock) {
      throw const ApiHttpException(
        423,
        'This station is manually locked. Switch it to Unlocked first.',
      );
    }
  }

  Map<String, Object?> _stationReuseState(Station s) {
    final lockedByResult = s.status == 'result_received';
    final unlockReady = lockedByResult && _isTimeReached(s.unlockAt);
    return {
      'cycle_no': s.cycleNo,
      'reuse_delay_minutes': s.reuseDelayMinutes,
      'locked_at': s.lockedAt,
      'unlock_at': s.unlockAt,
      'unlock_ready': unlockReady,
      'manual_locked': s.manualLock,
      'is_locked': lockedByResult || s.manualLock,
      'can_edit_delay': !lockedByResult && !s.manualLock && s.status == 'draft',
    };
  }

  Map<String, Object?> _publicUser(User u) => {
    'username': u.username,
    'role': u.role,
    'role_label': Rbac.roleLabels[u.role] ?? u.role,
    'active': u.isActive,
    'created_at': u.createdAt,
  };

  Future<void> _audit(String actor, String event, String detail) async {
    await db.appendAudit(
      vault,
      at: _nowIso(),
      actor: actor,
      event: event,
      detail: detail,
    );
  }

  void _clearAdminToken() {
    _adminToken = null;
    _deleteAdminTokenFile(_adminTokenFile, log: _log);
  }

  static void _deleteAdminTokenFile(File tokenFile, {logging.Logger? log}) {
    try {
      if (tokenFile.existsSync()) {
        tokenFile.deleteSync();
      }
    } on FileSystemException catch (err) {
      log?.warning('Failed to delete ${tokenFile.path}: $err');
    }
  }

  static bool _isLoopbackRequest(Request req) {
    // Fail-safe: requests carrying proxy forwarding headers may originate from
    // a remote client even if the proxy connects over loopback.
    for (final name in const ['x-forwarded-for', 'forwarded', 'x-real-ip']) {
      final value = _header(req, name);
      if (value != null && value.isNotEmpty) return false;
    }
    return _isLoopbackAddress(req.connectionInfo.remote.address);
  }

  static bool _isLoopbackAddress(IPAddress address) {
    final bytes = address.bytes;
    if (bytes.length == 4) {
      return bytes[0] == 127;
    }
    if (bytes.length == 16) {
      // IPv6 loopback (::1)
      var leadingZeros = true;
      for (var i = 0; i < 15; i++) {
        if (bytes[i] != 0) {
          leadingZeros = false;
          break;
        }
      }
      if (leadingZeros && bytes[15] == 1) return true;

      // IPv4-mapped IPv6 loopback (::ffff:127.0.0.0/104)
      for (var i = 0; i < 10; i++) {
        if (bytes[i] != 0) return false;
      }
      return bytes[10] == 0xff && bytes[11] == 0xff && bytes[12] == 127;
    }
    return false;
  }

  static String? _header(Request req, String name) {
    final values = req.headers[name];
    if (values == null || values.isEmpty) return null;
    return values.first.trim();
  }

  static String _pathParam(Request req, Symbol key) {
    final raw = req.rawPathParameters[key];
    if (raw == null || raw.isEmpty) {
      throw const ApiHttpException(400, 'Missing path parameter');
    }
    return Uri.decodeComponent(raw);
  }

  static Future<Map<String, dynamic>> _readJsonBody(Request req) async {
    final raw = await req.readAsString();
    if (raw.trim().isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiHttpException(422, 'Expected a JSON object');
    }
    return decoded;
  }

  static String _validateUsername(Object? raw) {
    if (raw is! String) {
      throw const ApiHttpException(422, 'Username must be 3..32 characters');
    }
    final clean = raw.trim().toLowerCase();
    if (clean.length < 3 ||
        clean.length > 32 ||
        !RegExp(r'^[a-z0-9_.-]+$').hasMatch(clean)) {
      throw const ApiHttpException(
        422,
        'Username must be 3..32 characters using letters, digits, _, ., or -',
      );
    }
    return clean;
  }

  static String _validateNewPassword(Object? raw) {
    if (raw is! String ||
        raw.length < Rbac.passwordMinLength ||
        raw.length > 128) {
      throw const ApiHttpException(
        422,
        'Password must be between ${Rbac.passwordMinLength} and 128 '
        'characters.',
      );
    }
    return raw;
  }

  static bool _isTimeReached(String? iso) {
    if (iso == null || iso.isEmpty) return false;
    return !DateTime.now().toUtc().isBefore(DateTime.parse(iso).toUtc());
  }

  static String _nowIso() => DateTime.now().toUtc().toIso8601String();

  static Response _jsonResponse(int statusCode, Object? payload) => Response(
    statusCode,
    body: Body.fromString(jsonEncode(payload), mimeType: MimeType.json),
  );
}
