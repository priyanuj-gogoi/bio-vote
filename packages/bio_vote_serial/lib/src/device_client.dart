import 'dart:async';

import 'package:bio_vote_protocol/bio_vote_protocol.dart';

import 'package:bio_vote_serial/src/serial_transport.dart';

/// Parsed key=value response from `PING` or `INFO`.
final class DeviceStatusSnapshot {
  /// Creates a [DeviceStatusSnapshot] from parsed device status fields.
  const DeviceStatusSnapshot({
    required this.deviceId,
    required this.firmwareVersion,
    required this.protocolVersion,
    required this.state,
    required this.stationId,
    required this.voters,
    required this.candidates,
    required this.voted,
    required this.hasKey,
    required this.sensorOk,
    required this.authenticated,
    this.corrupt = false,
  });

  /// Paired device identifier, or `UNPAIRED`.
  final String deviceId;

  /// Firmware semantic version reported by the device.
  final String firmwareVersion;

  /// Wire protocol version reported by the device.
  final int protocolVersion;

  /// Current device lifecycle state.
  final DeviceState state;

  /// Currently loaded station identifier, or `-` if none.
  final String stationId;

  /// Number of voters currently stored in the device vault.
  final int voters;

  /// Number of candidates currently configured on the device.
  final int candidates;

  /// Number of recorded votes on the device.
  final int voted;

  /// Whether a station signing key is stored on the device.
  final bool hasKey;

  /// Whether the R307 fingerprint sensor initialized cleanly.
  final bool sensorOk;

  /// Whether the device flash vault reported corruption on boot.
  final bool corrupt;

  /// Whether this client holds an active E2EE session with the device.
  final bool authenticated;

  /// Serializes this snapshot to a JSON map for API and WebSocket payloads.
  Map<String, Object?> toJson() => {
    'device_id': deviceId,
    'firmware_version': firmwareVersion,
    'protocol_version': protocolVersion,
    'state': state.wireName,
    'station_id': stationId,
    'voters': voters,
    'candidates': candidates,
    'voted': voted,
    'has_key': hasKey,
    'sensor_ok': sensorOk,
    'corrupt': corrupt,
    'authenticated': authenticated,
  };
}

/// Reply returned by a single stop-and-wait device command.
final class DeviceCommandReply {
  /// Creates a [DeviceCommandReply] for a completed device command.
  const DeviceCommandReply({
    required this.ok,
    required this.finalLine,
    this.events = const [],
    this.templateHex,
    this.resultLine,
  });

  /// Whether the command ended with `OK` or `CHALLENGE`/`RESULT`.
  final bool ok;

  /// Terminal response line received from the device.
  final String finalLine;

  /// Progress `EVT` lines emitted prior to [finalLine].
  final List<String> events;

  /// Hex-encoded 768-byte fingerprint template emitted during `ENROLL`.
  final String? templateHex;

  /// Signed `RESULT <body> <hmac>` line emitted during `RESULT`.
  final String? resultLine;
}

/// Stop-and-wait E2EE client managing an ESP32-S3 EVM device over serial.
final class EvmDeviceClient {
  /// Creates an [EvmDeviceClient] wrapping [transport].
  EvmDeviceClient(this.transport, {this.onWireLog});

  /// Underlying line-oriented serial transport.
  final SerialLineTransport transport;

  /// Optional callback receiving redacted `OUT`/`IN`/`SYS` log lines.
  final void Function(String direction, String line)? onWireLog;

  StreamSubscription<String>? _lineSub;
  EvmSecureChannelCodec? _codec;
  _PendingWaiter? _waiter;
  var _serialLock = Future<void>.value();

  String? _deviceId;
  DeviceStatusSnapshot? _lastStatus;
  var _sawConsoleNoise = false;
  var _sawBootReady = false;

  /// Whether the underlying [transport] is currently open.
  bool get isConnected => transport.isOpen;

  /// Whether an E2EE `SEC` session has been established.
  bool get isAuthenticated => _codec != null;

  /// Device identifier discovered during `PING` or pairing, if any.
  String? get deviceId => _deviceId;

  /// Most recent [DeviceStatusSnapshot] retrieved from the device.
  DeviceStatusSnapshot? get lastStatus => _lastStatus;

  /// Opens the serial port and checks `PING`.
  ///
  /// If [lookupDeviceKey] returns a 32-byte key for the advertised
  /// `device=<id>`, automatically completes the mutual E2EE handshake
  /// (`HELLO`/`CHALLENGE`/`AUTH`).
  Future<DeviceStatusSnapshot> connect({
    Future<List<int>?> Function(String deviceId)? lookupDeviceKey,
  }) async {
    await transport.open();
    _lineSub = transport.lines.listen(
      _onIncomingLine,
      onError: (Object err) {
        _waiter?.onError(err);
        _waiter = null;
      },
      onDone: () {
        _codec = null;
        _waiter?.onError(StateError('Serial transport closed'));
        _waiter = null;
      },
    );

    Future<DeviceCommandReply?> tryPingLoop({
      required int attempts,
      required Duration timeout,
      required Duration retryDelay,
    }) async {
      for (var attempt = 0; attempt < attempts; attempt++) {
        try {
          final reply = await _sendRawPlaintext('PING', timeout: timeout);
          if (reply.ok) return reply;
        } on Object {
          if (attempt + 1 < attempts) {
            await Future<void>.delayed(retryDelay);
          }
        }
      }
      return null;
    }

    _sawConsoleNoise = false;
    _sawBootReady = false;
    var pingReply = await tryPingLoop(
      attempts: 2,
      timeout: const Duration(milliseconds: 500),
      retryDelay: const Duration(milliseconds: 150),
    );
    if (pingReply == null && !_sawConsoleNoise && !_sawBootReady) {
      _log('SYS', 'No PING response or boot log; pulsing device reset');
      await transport.pulseReset();
    }
    pingReply ??= await tryPingLoop(
      attempts: 12,
      timeout: const Duration(milliseconds: 1500),
      retryDelay: const Duration(milliseconds: 350),
    );

    if (pingReply == null || !pingReply.ok) {
      final consoleHint = _sawConsoleNoise;
      await disconnect();
      if (consoleHint) {
        throw StateError(
          'Port ${transport.portName} is outputting ESP32/Jaguar system logs '
          'instead of Bio-Vote firmware. Plug into the ESP32-S3 "UART" '
          'Type-C port (GPIO 43/44 bridge, not the native "USB" port) and '
          'ensure main.toit is running or installed.',
        );
      }
      throw StateError(
        'Device did not respond to PING on ${transport.portName}. '
        'Check USB cable and firmware.',
      );
    }

    final snapshot = _snapshotFromPingReply(pingReply);
    if (snapshot.state != DeviceState.unpaired && lookupDeviceKey != null) {
      final dmk = await lookupDeviceKey(snapshot.deviceId);
      if (dmk != null) {
        await authenticate(deviceId: snapshot.deviceId, deviceMasterKey: dmk);
        final status = await info();
        return status;
      }
    }
    return snapshot;
  }

  /// Sends a plaintext `PING` to refresh device status prior to E2EE pairing.
  Future<DeviceStatusSnapshot> ping() async {
    final reply = await _sendRawPlaintext(
      'PING',
      timeout: const Duration(seconds: 3),
    );
    if (!reply.ok) {
      throw StateError('Device PING failed (${reply.finalLine})');
    }
    return _snapshotFromPingReply(reply);
  }

  DeviceStatusSnapshot _snapshotFromPingReply(DeviceCommandReply pingReply) {
    final kv = _parseKv(pingReply.finalLine);
    final devId = kv['device'] ?? 'UNKNOWN';
    _deviceId = devId;
    final state = DeviceState.fromWire(kv['state'] ?? 'EMPTY');

    _lastStatus = DeviceStatusSnapshot(
      deviceId: devId,
      firmwareVersion: kv['fw'] ?? EvmLimits.firmwareVersion,
      protocolVersion:
          int.tryParse(kv['proto'] ?? '${EvmLimits.protocolVersion}') ??
          EvmLimits.protocolVersion,
      state: state,
      stationId: kv['station'] ?? '-',
      voters: int.tryParse(kv['voters'] ?? '0') ?? 0,
      candidates: int.tryParse(kv['candidates'] ?? '0') ?? 0,
      voted: int.tryParse(kv['voted'] ?? '0') ?? 0,
      hasKey: kv['key'] == '1',
      sensorOk: kv['sensor'] != '0',
      corrupt: kv['corrupt'] == '1',
      authenticated: false,
    );
    return _lastStatus!;
  }

  /// Pairs an `UNPAIRED` factory device with a new 32-byte [deviceMasterKey].
  ///
  /// Requires physical button confirmation on the ESP32-S3 hardware.
  Future<void> pairNewDevice({
    required String deviceId,
    required List<int> deviceMasterKey,
    void Function(String event)? onEvent,
  }) async {
    final keyHex = EvmCrypto.bytesToHex(deviceMasterKey);
    final reply = await _sendRawPlaintext(
      'PAIR_BEGIN $deviceId $keyHex',
      timeout: const Duration(seconds: 35),
      onEvent: onEvent,
      redactLog: 'PAIR_BEGIN $deviceId <REDACTED_KEY>',
    );
    if (!reply.ok) {
      throw StateError('Device pairing failed (${reply.finalLine})');
    }
    _deviceId = deviceId;
    await authenticate(deviceId: deviceId, deviceMasterKey: deviceMasterKey);
  }

  /// Performs mutual challenge-response authentication and starts E2EE.
  Future<void> authenticate({
    required String deviceId,
    required List<int> deviceMasterKey,
  }) async {
    final serverNonce = EvmCrypto.randomBytes(32);
    final nsHex = EvmCrypto.bytesToHex(serverNonce);

    final chalReply = await _sendRawPlaintext(
      'HELLO $nsHex',
      timeout: const Duration(seconds: 5),
    );
    if (!chalReply.finalLine.startsWith('CHALLENGE ')) {
      throw StateError('Unexpected HELLO reply: ${chalReply.finalLine}');
    }
    final parts = chalReply.finalLine.split(' ');
    if (parts.length != 4) {
      throw FormatException('Malformed CHALLENGE: ${chalReply.finalLine}');
    }
    final advertisedId = parts[1];
    if (advertisedId != deviceId) {
      throw SecurityVerificationException(
        'Device ID mismatch: expected $deviceId, got $advertisedId',
      );
    }
    final deviceNonce = EvmCrypto.hexToBytes(parts[2]);
    final deviceProof = EvmCrypto.hexToBytes(parts[3]);

    final derived = await EvmSessionKeys.derive(
      deviceId: deviceId,
      deviceMasterKey: deviceMasterKey,
      serverNonce: serverNonce,
      deviceNonce: deviceNonce,
    );

    final expectedProof = EvmCrypto.hexToBytes(derived.deviceProofHex);
    if (!EvmCrypto.constantTimeEquals(deviceProof, expectedProof)) {
      throw const SecurityVerificationException(
        'Device authentication proof failed — untrusted or mismatched '
        'device key.',
      );
    }

    final authReply = await _sendRawPlaintext(
      'AUTH ${derived.serverProofHex}',
      timeout: const Duration(seconds: 5),
    );
    if (!authReply.ok) {
      throw SecurityVerificationException(
        'Device rejected server AUTH proof (${authReply.finalLine})',
      );
    }

    _deviceId = deviceId;
    _codec = EvmSecureChannelCodec.server(derived.keys);
    _log(
      'SYS',
      'E2EE AES-256-CBC+HMAC-SHA256 session established with $deviceId',
    );
  }

  /// Sends an encrypted command over the established E2EE channel.
  Future<DeviceCommandReply> sendEncrypted(
    String command, {
    Duration timeout = const Duration(seconds: 8),
    void Function(String event)? onEvent,
    String? logSummary,
  }) => _enqueue(() async {
    final codec = _codec;
    if (codec == null) {
      throw StateError('Device E2EE session is not authenticated');
    }
    final wire = await codec.encodeLine(command);
    final reply = await _dispatchAndAwait(
      wireLine: wire,
      commandLabel: logSummary ?? _redactCommandForLog(command),
      timeout: timeout,
      onEvent: onEvent,
    );
    return reply;
  });

  /// Queries full device status via encrypted `INFO`.
  Future<DeviceStatusSnapshot> info() async {
    final reply = await sendEncrypted('INFO');
    if (!reply.ok) {
      throw StateError('INFO failed (${reply.finalLine})');
    }
    final kv = _parseKv(reply.finalLine);
    final snap = DeviceStatusSnapshot(
      deviceId: kv['device'] ?? (_deviceId ?? 'UNKNOWN'),
      firmwareVersion: kv['fw'] ?? EvmLimits.firmwareVersion,
      protocolVersion:
          int.tryParse(kv['proto'] ?? '${EvmLimits.protocolVersion}') ??
          EvmLimits.protocolVersion,
      state: DeviceState.fromWire(kv['state'] ?? 'EMPTY'),
      stationId: kv['station'] ?? '-',
      voters: int.tryParse(kv['voters'] ?? '0') ?? 0,
      candidates: int.tryParse(kv['candidates'] ?? '0') ?? 0,
      voted: int.tryParse(kv['voted'] ?? '0') ?? 0,
      hasKey: kv['key'] == '1',
      sensorOk: kv['sensor'] != '0',
      corrupt: kv['corrupt'] == '1',
      authenticated: true,
    );
    _lastStatus = snap;
    return snap;
  }

  /// Enrolls a fingerprint via `ENROLL` and returns the 768-byte hex template.
  Future<({String templateHex, int score})> enroll({
    void Function(String event)? onEvent,
  }) async {
    final reply = await sendEncrypted(
      'ENROLL',
      timeout: const Duration(seconds: 45),
      onEvent: onEvent,
    );
    if (!reply.ok) {
      throw StateError('Enrolment failed (${reply.finalLine})');
    }
    final tmpl = reply.templateHex;
    if (tmpl == null || tmpl.length != EvmLimits.templateHexLength) {
      throw StateError('Device did not return a complete 768-byte template.');
    }
    final kv = _parseKv(reply.finalLine);
    return (templateHex: tmpl, score: int.tryParse(kv['score'] ?? '0') ?? 0);
  }

  /// Stages [templateHex] as the active duplicate-check candidate (`DUP_SET`).
  Future<void> dupSet(String templateHex) async {
    final r = await sendEncrypted(
      'DUP_SET $templateHex',
      // Firmware waits up to 10.5s for finger removal after `OK enrolled`.
      timeout: const Duration(seconds: 20),
      logSummary: 'DUP_SET <768B_TEMPLATE_REDACTED>',
    );
    if (!r.ok) throw StateError('DUP_SET failed (${r.finalLine})');
  }

  /// Matches the staged candidate against [templateHex] (`DUP_COMPARE`).
  Future<({bool duplicate, int score})> dupCompare(String templateHex) async {
    final r = await sendEncrypted(
      'DUP_COMPARE $templateHex',
      timeout: const Duration(seconds: 10),
      logSummary: 'DUP_COMPARE <768B_TEMPLATE_REDACTED>',
    );
    if (!r.ok) throw StateError('DUP_COMPARE failed (${r.finalLine})');
    final kv = _parseKv(r.finalLine);
    return (
      duplicate: kv['duplicate'] == '1',
      score: int.tryParse(kv['score'] ?? '0') ?? 0,
    );
  }

  /// Clears the staged duplicate-check candidate from device RAM (`DUP_CLEAR`).
  Future<void> dupClear() async {
    await sendEncrypted('DUP_CLEAR', timeout: const Duration(seconds: 5));
  }

  /// Initializes a new station provisioning session (`STATION_BEGIN`).
  Future<void> stationBegin(String stationId, {int cycleNo = 1}) async {
    final r = await sendEncrypted(
      'STATION_BEGIN $stationId $cycleNo',
      timeout: const Duration(seconds: 15),
    );
    if (!r.ok) throw StateError('STATION_BEGIN failed (${r.finalLine})');
  }

  /// Uploads an enrolled voter's [ref] and [templateHex] (`VOTER_ADD`).
  Future<void> voterAdd(String ref, String templateHex) async {
    final r = await sendEncrypted(
      'VOTER_ADD $ref $templateHex',
      timeout: const Duration(seconds: 10),
      logSummary: 'VOTER_ADD $ref <768B_TEMPLATE_REDACTED>',
    );
    if (!r.ok) throw StateError('VOTER_ADD $ref failed (${r.finalLine})');
  }

  /// Configures 2 or 3 candidate [names] for the loading station (`CANDS`).
  Future<void> setCandidates(List<String> names) async {
    final r = await sendEncrypted('CANDS ${names.join('|')}');
    if (!r.ok) throw StateError('CANDS failed (${r.finalLine})');
  }

  /// Commits the station signing [keyHex] and locks provisioning.
  Future<void> stationCommit(String keyHex) async {
    final r = await sendEncrypted(
      'STATION_COMMIT $keyHex',
      logSummary: 'STATION_COMMIT <STATION_KEY_REDACTED>',
    );
    if (!r.ok) throw StateError('STATION_COMMIT failed (${r.finalLine})');
  }

  /// Runs a 1:N fingerprint identification latency benchmark (`BENCH`).
  Future<String> bench() async {
    final r = await sendEncrypted(
      'BENCH',
      timeout: const Duration(seconds: 60),
    );
    if (!r.ok) throw StateError('BENCH failed (${r.finalLine})');
    return r.finalLine;
  }

  /// Transitions a `PROVISIONED` device into standalone `VOTING` (`START`).
  Future<void> startVoting() async {
    final r = await sendEncrypted('START');
    if (!r.ok) throw StateError('START failed (${r.finalLine})');
  }

  /// Closes active voting using the station signing [keyHex] (`CLOSE`).
  Future<void> closeVoting(String keyHex) async {
    final r = await sendEncrypted(
      'CLOSE $keyHex',
      logSummary: 'CLOSE <STATION_KEY_REDACTED>',
    );
    if (!r.ok) throw StateError('CLOSE failed (${r.finalLine})');
  }

  /// Fetches the HMAC-SHA256 signed `RESULT` payload from a closed device.
  Future<String> fetchResult() async {
    final r = await sendEncrypted('RESULT');
    if (!r.ok || r.resultLine == null) {
      throw StateError('RESULT failed (${r.finalLine})');
    }
    return r.resultLine!;
  }

  /// Wipes station data from the device flash vault (`WIPE YES`).
  Future<void> wipe() async {
    final r = await sendEncrypted(
      'WIPE YES',
      timeout: const Duration(seconds: 15),
    );
    if (!r.ok) throw StateError('WIPE YES failed (${r.finalLine})');
  }

  /// Tears down the E2EE session and closes the underlying serial transport.
  Future<void> disconnect() async {
    _codec = null;
    _lastStatus = null;
    _waiter?.onError(StateError('Disconnected'));
    _waiter = null;
    await _lineSub?.cancel();
    _lineSub = null;
    await transport.close();
  }

  // ---------------- Internals ----------------

  Future<DeviceCommandReply> _sendRawPlaintext(
    String line, {
    required Duration timeout,
    void Function(String event)? onEvent,
    String? redactLog,
  }) => _enqueue(
    () => _dispatchAndAwait(
      wireLine: line,
      commandLabel: redactLog ?? line,
      timeout: timeout,
      onEvent: onEvent,
      expectPlaintext: true,
    ),
  );

  Future<T> _enqueue<T>(Future<T> Function() op) {
    final next = _serialLock.then((_) => op());
    _serialLock = next.then((_) {}, onError: (_) {});
    return next;
  }

  Future<DeviceCommandReply> _dispatchAndAwait({
    required String wireLine,
    required String commandLabel,
    required Duration timeout,
    void Function(String event)? onEvent,
    bool expectPlaintext = false,
  }) async {
    if (!transport.isOpen) {
      throw StateError('Serial transport is not open');
    }
    if (_waiter != null) {
      throw StateError('Concurrent serial command in progress');
    }

    final completer = Completer<DeviceCommandReply>();
    final events = <String>[];
    String? templateHex;
    Timer? timer;

    void resetTimer() {
      timer?.cancel();
      timer = Timer(timeout, () {
        if (!completer.isCompleted) {
          _waiter = null;
          completer.completeError(
            TimeoutException('Device timeout waiting for $commandLabel'),
          );
        }
      });
    }

    _waiter = _PendingWaiter(
      expectPlaintext: expectPlaintext,
      onLine: (decodedLine) {
        resetTimer();
        _log('IN', _redactLineForLog(decodedLine));

        if (decodedLine.startsWith('EVT ')) {
          events.add(decodedLine);
          onEvent?.call(decodedLine);
        } else if (decodedLine.startsWith('TEMPLATE ')) {
          templateHex = decodedLine.substring('TEMPLATE '.length).trim();
        } else if (decodedLine.startsWith('RESULT ')) {
          timer?.cancel();
          _waiter = null;
          if (!completer.isCompleted) {
            completer.complete(
              DeviceCommandReply(
                ok: true,
                finalLine: decodedLine,
                events: events,
                resultLine: decodedLine,
              ),
            );
          }
        } else if (decodedLine.startsWith('CHALLENGE ')) {
          timer?.cancel();
          _waiter = null;
          if (!completer.isCompleted) {
            completer.complete(
              DeviceCommandReply(
                ok: true,
                finalLine: decodedLine,
                events: events,
              ),
            );
          }
        } else if (decodedLine.startsWith('OK')) {
          timer?.cancel();
          _waiter = null;
          if (!completer.isCompleted) {
            completer.complete(
              DeviceCommandReply(
                ok: true,
                finalLine: decodedLine,
                events: events,
                templateHex: templateHex,
              ),
            );
          }
        } else if (decodedLine.startsWith('ERR')) {
          timer?.cancel();
          _waiter = null;
          if (!completer.isCompleted) {
            completer.complete(
              DeviceCommandReply(
                ok: false,
                finalLine: decodedLine,
                events: events,
              ),
            );
          }
        }
      },
      onError: (err) {
        timer?.cancel();
        _waiter = null;
        if (!completer.isCompleted) completer.completeError(err);
      },
    );

    resetTimer();
    _log('OUT', commandLabel);
    await transport.writeLine(wireLine);
    final reply = await completer.future;
    return reply;
  }

  Future<void> _onIncomingLine(String rawLine) async {
    final waiter = _waiter;
    if (rawLine.startsWith('EVT boot ')) {
      _sawBootReady = true;
      _log('IN', rawLine);
      if (_codec != null) {
        _codec = null;
        _lastStatus = null;
        waiter?.onError(
          StateError('Device rebooted during active E2EE session: $rawLine'),
        );
      }
      return;
    }
    if (waiter == null) return;

    try {
      if (!waiter.expectPlaintext && _codec != null) {
        if (!rawLine.startsWith('SEC ')) {
          _codec = null;
          _lastStatus = null;
          throw SecurityVerificationException(
            'Rejected unencrypted device reply during E2EE session: $rawLine',
          );
        }
        final decoded = await _codec!.decodeLine(rawLine);
        waiter.onLine(decoded);
      } else {
        if (rawLine.startsWith('[jaguar]') ||
            rawLine.startsWith('[wifi]') ||
            rawLine.startsWith('[toit]') ||
            rawLine.startsWith('ESP-ROM:') ||
            rawLine.startsWith('rst:0x')) {
          _sawConsoleNoise = true;
        }
        waiter.onLine(rawLine);
      }
    } on Object catch (e) {
      waiter.onError(e);
    }
  }

  void _log(String dir, String line) {
    onWireLog?.call(dir, line);
  }

  static Map<String, String> _parseKv(String line) {
    final map = <String, String>{};
    for (final token in line.split(RegExp(r'\s+'))) {
      final eq = token.indexOf('=');
      if (eq > 0) {
        map[token.substring(0, eq)] = token.substring(eq + 1);
      }
    }
    return map;
  }

  static String _redactCommandForLog(String cmd) {
    if (cmd.startsWith('DUP_SET ')) return 'DUP_SET <REDACTED>';
    if (cmd.startsWith('DUP_COMPARE ')) return 'DUP_COMPARE <REDACTED>';
    if (cmd.startsWith('VOTER_ADD ')) {
      final parts = cmd.split(' ');
      return parts.length >= 2
          ? 'VOTER_ADD ${parts[1]} <REDACTED>'
          : 'VOTER_ADD <REDACTED>';
    }
    if (cmd.startsWith('STATION_COMMIT ')) return 'STATION_COMMIT <REDACTED>';
    if (cmd.startsWith('CLOSE ')) return 'CLOSE <REDACTED>';
    return cmd;
  }

  static String _redactLineForLog(String line) {
    if (line.startsWith('TEMPLATE ')) return 'TEMPLATE <768B_REDACTED>';
    return line;
  }
}

final class _PendingWaiter {
  _PendingWaiter({
    required this.expectPlaintext,
    required this.onLine,
    required this.onError,
  });

  final bool expectPlaintext;
  final void Function(String decodedLine) onLine;
  final void Function(Object err) onError;
}
