import 'dart:async';
import 'dart:convert';

import 'package:bio_vote/src/db/database.dart';
import 'package:bio_vote/src/http/api_error.dart';
import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:bio_vote_serial/bio_vote_serial.dart';
import 'package:drift/drift.dart';

/// Factory callback constructing a [SerialLineTransport] for a port name.
typedef TransportFactory = SerialLineTransport Function(String portName);

/// Server-side manager for the physically attached ESP32-S3 EVM device over
/// host serial (`COMx` / `/dev/tty*`), replacing browser Web Serial.
///
/// All raw biometric templates, station keys, and device master keys stay
/// strictly inside server memory and the encrypted E2EE serial channel.
final class DeviceManager {
  /// Creates a [DeviceManager] backed by [db] and [vault].
  DeviceManager({
    required this.db,
    required this.vault,
    TransportFactory? transportFactory,
    List<SerialPortInfo> Function()? portLister,
  }) : _transportFactory = transportFactory ?? NativeSerialTransport.new,
       _portLister = portLister ?? NativeSerialTransport.listAvailablePorts;

  /// Drift/SQLite persistence database.
  final EvmDatabase db;

  /// Domain-separated AES-256-GCM server vault.
  final ServerVault vault;
  final TransportFactory _transportFactory;
  final List<SerialPortInfo> Function() _portLister;

  final _eventsController = StreamController<Map<String, Object?>>.broadcast();

  EvmDeviceClient? _client;
  String? _currentPort;
  var _currentActor = 'system';
  String? _currentStationContext;
  var _busy = false;

  /// Broadcast stream of redacted serial logs, status updates, and events.
  Stream<Map<String, Object?>> get eventStream => _eventsController.stream;

  /// Whether a serial device connection is currently open.
  bool get isConnected => _client != null && _client!.isConnected;

  /// Whether an authenticated E2EE session is active with the device.
  bool get isAuthenticated => _client != null && _client!.isAuthenticated;

  /// Name of the currently attached serial port, or `null`.
  String? get currentPort => _currentPort;

  /// Most recent status snapshot received from the connected device.
  DeviceStatusSnapshot? get lastStatus => _client?.lastStatus;

  /// Lists host serial ports available for device connection.
  List<SerialPortInfo> listPorts() => _portLister();

  /// Returns a JSON-serializable snapshot of connection and device status.
  Map<String, Object?> statusSnapshot() => {
    'connected': isConnected,
    'authenticated': isAuthenticated,
    'port': _currentPort,
    'busy': _busy,
    'device': _client?.lastStatus?.toJson(),
  };

  /// Connects to [portName] and performs mutual E2EE authentication using the
  /// paired Device Master Key stored in SQLite (sealed with AES-256-GCM).
  Future<Map<String, Object?>> connect(
    String portName, {
    required String actor,
    SerialLineTransport? overrideTransport,
  }) => _withLock(actor, null, () async {
    if (_client != null) {
      await _disconnectInternal();
    }
    final transport = overrideTransport ?? _transportFactory(portName);
    final client = EvmDeviceClient(transport, onWireLog: _recordWireLog);
    _client = client;
    _currentPort = portName;

    try {
      final status = await client.connect(
        lookupDeviceKey: (deviceId) async {
          final row = await (db.select(
            db.pairedDevices,
          )..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();
          if (row == null) {
            throw ApiHttpException(
              409,
              'Device "$deviceId" is paired to another host or not registered '
              'on this server. Pair it first.',
            );
          }
          if (row.isRevoked) {
            throw ApiHttpException(
              403,
              'Device "$deviceId" has been revoked by an administrator.',
            );
          }
          final dmk = await vault.openDeviceKey(row.keyEnc, deviceId: deviceId);
          return dmk;
        },
      );

      if (status.authenticated) {
        final now = _nowIso();
        await (db.update(
          db.pairedDevices,
        )..where((t) => t.deviceId.equals(status.deviceId))).write(
          PairedDevicesCompanion(
            lastSeenAt: Value(now),
            lastPort: Value(portName),
          ),
        );
        await _appendAudit(
          actor,
          'device_connected_e2ee',
          'device=${status.deviceId} port=$portName '
              'state=${status.state.wireName}',
        );
      }
      _broadcastStatus();
      return statusSnapshot();
    } catch (e) {
      await _disconnectInternal();
      rethrow;
    }
  });

  /// Pairs an `UNPAIRED` factory ESP32-S3 device on [portName], requiring
  /// physical confirmation on the device button, then starts an E2EE session.
  Future<Map<String, Object?>> pairDevice(
    String portName, {
    required String actor,
    String? customDeviceId,
    SerialLineTransport? overrideTransport,
  }) => _withLock(actor, null, () async {
    EvmDeviceClient? client;
    DeviceStatusSnapshot? pre;
    if (overrideTransport == null &&
        _client != null &&
        _client!.isConnected &&
        _currentPort == portName &&
        _client!.lastStatus?.state == DeviceState.unpaired) {
      try {
        client = _client;
        pre = await client!.ping();
      } on Object {
        client = null;
        pre = null;
      }
    }

    if (client == null || pre == null) {
      if (_client != null) {
        await _disconnectInternal();
      }
      final transport = overrideTransport ?? _transportFactory(portName);
      client = EvmDeviceClient(transport, onWireLog: _recordWireLog);
      _client = client;
      _currentPort = portName;
    }

    try {
      pre ??= await client.connect();
      if (pre.state != DeviceState.unpaired) {
        throw ApiHttpException(
          409,
          'Device "${pre.deviceId}" is already paired '
          '(state=${pre.state.wireName}). Connect to it instead.',
        );
      }
      final randomSuffix = EvmCrypto.bytesToHex(
        EvmCrypto.randomBytes(3),
      ).toUpperCase();
      final deviceId =
          (customDeviceId != null && customDeviceId.trim().isNotEmpty)
          ? customDeviceId.trim()
          : ((pre.deviceId == 'UNKNOWN' || pre.deviceId == 'UNPAIRED')
                ? 'EVM-S3-$randomSuffix'
                : pre.deviceId);
      if (!EvmLimits.stationIdRegex.hasMatch(deviceId)) {
        throw const ApiHttpException(
          422,
          'Device ID must be 1..15 characters (letters, digits, _, -).',
        );
      }

      final existing = await (db.select(
        db.pairedDevices,
      )..where((t) => t.deviceId.equals(deviceId))).getSingleOrNull();
      if (existing != null && !existing.isRevoked) {
        throw ApiHttpException(
          409,
          'Device "$deviceId" is already paired. '
          'Revoke it first before re-pairing.',
        );
      }

      final dmk = EvmCrypto.randomBytes(32);
      final sas = (await EvmCrypto.sha256Hex(
        dmk,
      )).substring(0, 6).toUpperCase();
      _broadcastEvent('pairing', 'EVT pairing_sas code=$sas device=$deviceId');
      await client.pairNewDevice(
        deviceId: deviceId,
        deviceMasterKey: dmk,
        onEvent: (evt) => _broadcastEvent('pairing', evt),
      );

      final sealedKey = await vault.sealDeviceKey(dmk, deviceId: deviceId);
      final now = _nowIso();
      await db
          .into(db.pairedDevices)
          .insertOnConflictUpdate(
            PairedDevicesCompanion.insert(
              deviceId: deviceId,
              keyEnc: sealedKey,
              pairedAt: now,
              pairedBy: actor,
              lastSeenAt: Value(now),
              lastPort: Value(portName),
              isRevoked: const Value(false),
            ),
          );

      await client.info();
      await _appendAudit(
        actor,
        'device_paired',
        'device=$deviceId port=$portName',
      );
      _broadcastStatus();
      return statusSnapshot();
    } catch (e) {
      await _disconnectInternal();
      rethrow;
    }
  });

  /// Disconnects any active device serial session and logs an audit entry.
  Future<Map<String, Object?>> disconnect({required String actor}) =>
      _withLock(actor, null, () async {
        await _disconnectInternal();
        await _appendAudit(actor, 'device_disconnected', 'serial disconnected');
        _broadcastStatus();
        return statusSnapshot();
      });

  /// Enrolls a voter using the attached R307 sensor, performs cross-station
  /// biometric duplicate detection directly between server & device over E2EE,
  /// and atomically persists the sealed template in SQLite.
  Future<Map<String, Object?>> enrollAndSaveVoter({
    required String stationId,
    required String name,
    required String voterId,
    required String actor,
    String? dob,
    String? gender,
  }) => _withLock(actor, stationId, () async {
    final client = _requireAuthenticatedClient();
    final station = await _requireEditableStation(stationId);

    final existingVoterId = await (db.select(
      db.voters,
    )..where((t) => t.voterId.equals(voterId.trim()))).getSingleOrNull();
    if (existingVoterId != null) {
      throw const ApiHttpException(409, 'This voter ID is already enrolled.');
    }

    final stationVoters = await (db.select(
      db.voters,
    )..where((t) => t.stationId.equals(stationId))).get();
    if (stationVoters.length >= EvmLimits.maxVotersPerStation) {
      throw const ApiHttpException(
        409,
        'A station holds at most ${EvmLimits.maxVotersPerStation} voters.',
      );
    }

    _broadcastEvent('enroll', 'EVT starting_enrolment');
    final enrolled = await client.enroll(
      onEvent: (evt) => _broadcastEvent('enroll', evt),
    );
    final tmplBytes = EvmLimits.parseAndValidateTemplateHex(
      enrolled.templateHex,
    );
    if (tmplBytes == null) {
      throw const ApiHttpException(
        422,
        'Captured template failed biometric quality validation.',
      );
    }

    // Cross-station global duplicate check in RAM + R307 hardware matcher
    final metaBefore = await (db.select(
      db.biometricRegistryMeta,
    )..where((t) => t.singleton.equals(1))).getSingle();
    final allVoters =
        await (db.select(db.voters)..orderBy([
              (t) => OrderingTerm.asc(t.stationId),
              (t) => OrderingTerm.asc(t.ref),
            ]))
            .get();

    if (allVoters.isNotEmpty) {
      _broadcastEvent(
        'enroll',
        'EVT checking_duplicates total=${allVoters.length}',
      );
      await client.dupSet(enrolled.templateHex);
      try {
        for (var i = 0; i < allVoters.length; i++) {
          final row = allVoters[i];
          final existingBytes = await vault.openTemplate(
            row.templateEnc,
            stationId: row.stationId,
            ref: row.ref,
          );
          final cmp = await client.dupCompare(
            EvmCrypto.bytesToHex(existingBytes),
          );
          if (cmp.duplicate) {
            throw ApiHttpException(
              409,
              'Duplicate fingerprint detected: already registered at station '
              '${row.stationId} (record ${row.ref}, score=${cmp.score}).',
            );
          }
        }
      } finally {
        await client.dupClear().catchError((_) {});
      }
    }

    // Atomically commit voter if registry revision has not changed
    late String newRef;
    late int newCount;
    late int nextRevision;

    await db.rawSqlite.writeTransaction((tx) async {
      final revRow = await tx.get(
        'SELECT revision FROM biometric_registry_meta WHERE singleton = 1',
      );
      final currentRev = revRow['revision'] as int;
      if (currentRev != metaBefore.revision) {
        throw const ApiHttpException(
          409,
          'The global fingerprint registry changed during duplicate checking. '
          'Repeat enrolment.',
        );
      }

      final refRows = await tx.getAll(
        'SELECT ref FROM voters WHERE station_id = ?',
        [stationId],
      );
      if (refRows.length >= EvmLimits.maxVotersPerStation) {
        throw const ApiHttpException(
          409,
          'A station holds at most ${EvmLimits.maxVotersPerStation} voters.',
        );
      }
      var maxSeq = 0;
      for (final r in refRows) {
        final refStr = r['ref'] as String;
        final n = int.tryParse(refStr.substring(1)) ?? 0;
        if (n > maxSeq) maxSeq = n;
      }
      final seq = maxSeq + 1;
      newRef = 'V${seq.toString().padLeft(3, '0')}';
      newCount = refRows.length + 1;
      nextRevision = currentRev + 1;

      final sealedTemplate = await vault.sealTemplate(
        tmplBytes,
        stationId: stationId,
        ref: newRef,
      );
      final now = _nowIso();

      await tx.execute(
        'INSERT INTO voters (station_id, ref, name, voter_id, dob, gender, '
        'template_enc, enrolled_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        [
          stationId,
          newRef,
          name.trim(),
          voterId.trim(),
          dob,
          gender,
          sealedTemplate,
          now,
        ],
      );
      await tx.execute(
        'UPDATE biometric_registry_meta SET revision = ? WHERE singleton = 1',
        [nextRevision],
      );
      if (station.status == 'loaded') {
        await tx.execute(
          "UPDATE stations SET status = 'draft' WHERE station_id = ?",
          [stationId],
        );
      }
      await tx.execute(
        "UPDATE station_cycles SET registered_count = ?, status = 'draft' "
        'WHERE station_id = ? AND cycle_no = ?',
        [newCount, stationId, station.cycleNo],
      );
    });

    await _appendAudit(
      actor,
      'voter_enrolled',
      '$stationId/$newRef registry_revision=$nextRevision '
          'score=${enrolled.score}',
    );
    _broadcastEvent('enroll', 'EVT voter_saved ref=$newRef');
    return {
      'ref': newRef,
      'count': newCount,
      'score': enrolled.score,
      'registry_revision': nextRevision,
    };
  });

  /// Loads a station's voters, candidates, and signing key onto the device
  /// over E2EE serial.
  Future<Map<String, Object?>> loadStationToDevice({
    required String stationId,
    required String actor,
  }) => _withLock(actor, stationId, () async {
    final client = _requireAuthenticatedClient();
    final station = await _requireEditableStation(stationId);

    final cands =
        await (db.select(db.candidates)
              ..where((t) => t.stationId.equals(stationId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    if (cands.length < EvmLimits.minCandidates) {
      throw const ApiHttpException(409, 'Set at least 2 candidates first.');
    }

    final voters =
        await (db.select(db.voters)
              ..where((t) => t.stationId.equals(stationId))
              ..orderBy([(t) => OrderingTerm.asc(t.ref)]))
            .get();
    if (voters.isEmpty) {
      throw const ApiHttpException(409, 'Enrol at least one voter first.');
    }

    final devInfo = await client.info();
    if (devInfo.state == DeviceState.voting) {
      throw const ApiHttpException(
        409,
        'Device is in VOTING state. Close voting and collect its result first.',
      );
    }
    if (devInfo.state == DeviceState.closed) {
      final devSid = devInfo.stationId == '-' ? stationId : devInfo.stationId;
      final devStation = await (db.select(
        db.stations,
      )..where((t) => t.stationId.equals(devSid))).getSingleOrNull();
      final completedOther =
          devStation != null &&
          devStation.status == 'result_received' &&
          devSid != stationId;
      final reopenedSame =
          devStation != null &&
          devSid == stationId &&
          devStation.status == 'draft' &&
          devStation.cycleNo > 1 &&
          !devStation.manualLock;
      final archivedOther =
          devStation != null &&
          devSid != stationId &&
          devStation.status == 'draft' &&
          devStation.cycleNo > 1;
      if (!completedOther && !reopenedSame && !archivedOther) {
        throw const ApiHttpException(
          409,
          'Closed device holds uncollected or active station data. '
          'Collect its result before wiping.',
        );
      }
      await client.wipe();
    }

    final stationKey = await vault.openStationKey(
      station.keyEnc,
      stationId: stationId,
      cycleNo: station.cycleNo,
    );
    final keyHex = EvmCrypto.bytesToHex(stationKey);

    _broadcastEvent('load', 'EVT station_begin $stationId');
    await client.stationBegin(stationId, cycleNo: station.cycleNo);

    for (var i = 0; i < voters.length; i++) {
      final v = voters[i];
      final tmpl = await vault.openTemplate(
        v.templateEnc,
        stationId: stationId,
        ref: v.ref,
      );
      await client.voterAdd(v.ref, EvmCrypto.bytesToHex(tmpl));
      _broadcastEvent('load', 'EVT voter_loaded ${i + 1}/${voters.length}');
    }

    await client.setCandidates(cands.map((c) => c.name).toList());
    await client.stationCommit(keyHex);

    final now = _nowIso();
    await (db.update(
      db.stations,
    )..where((t) => t.stationId.equals(stationId))).write(
      StationsCompanion(status: const Value('loaded'), loadedAt: Value(now)),
    );
    await (db.update(db.stationCycles)..where(
          (t) =>
              t.stationId.equals(stationId) & t.cycleNo.equals(station.cycleNo),
        ))
        .write(const StationCyclesCompanion(status: Value('loaded')));

    await _appendAudit(
      actor,
      'station_loaded',
      '$stationId cycle=${station.cycleNo} voters=${voters.length}',
    );
    await client.info();
    _broadcastStatus();
    return {
      'status': 'loaded',
      'station_id': stationId,
      'voters': voters.length,
      'candidates': cands.map((c) => c.name).toList(),
    };
  });

  /// Runs a 1:N biometric search speed benchmark on the connected device.
  Future<Map<String, Object?>> benchmarkDevice({required String actor}) =>
      _withLock(actor, null, () async {
        final client = _requireAuthenticatedClient();
        final reply = await client.bench();
        await client.info();
        _broadcastStatus();
        return {'result': reply};
      });

  /// Transitions the loaded device into standalone `VOTING` mode.
  Future<Map<String, Object?>> startVoting({required String actor}) =>
      _withLock(actor, null, () async {
        final client = _requireAuthenticatedClient();
        await client.startVoting();
        final info = await client.info();
        await _appendAudit(
          actor,
          'voting_started_on_device',
          'device=${info.deviceId} station=${info.stationId}',
        );
        _broadcastStatus();
        return statusSnapshot();
      });

  /// Wipes station data from the connected device flash vault.
  Future<Map<String, Object?>> wipeDevice({required String actor}) =>
      _withLock(actor, null, () async {
        final client = _requireAuthenticatedClient();
        await client.wipe();
        await client.info();
        await _appendAudit(actor, 'device_wiped', 'device=${client.deviceId}');
        _broadcastStatus();
        return statusSnapshot();
      });

  /// Closes voting on the device with the server-sealed station key, fetches
  /// the signed result, verifies it, and stores it in SQLite.
  Future<Map<String, Object?>> closeAndCollectResult({
    required String stationId,
    required String actor,
  }) => _withLock(actor, stationId, () async {
    final client = _requireAuthenticatedClient();
    final station = await (db.select(
      db.stations,
    )..where((t) => t.stationId.equals(stationId))).getSingleOrNull();
    if (station == null) {
      throw ApiHttpException(404, "Station '$stationId' not found");
    }
    if (station.status == 'result_received') {
      throw const ApiHttpException(
        409,
        'A verified result has already been received for this station cycle.',
      );
    }

    final info = await client.info();
    if (info.stationId != '-' && info.stationId != stationId) {
      throw ApiHttpException(
        409,
        'Connected device holds station ${info.stationId}, not $stationId.',
      );
    }
    if (info.state == DeviceState.voting) {
      final stationKey = await vault.openStationKey(
        station.keyEnc,
        stationId: stationId,
        cycleNo: station.cycleNo,
      );
      await client.closeVoting(EvmCrypto.bytesToHex(stationKey));
    } else if (info.state != DeviceState.closed) {
      throw ApiHttpException(
        409,
        'Device is in ${info.state.wireName} state; no result to collect.',
      );
    }

    final resultLine = await client.fetchResult();
    await client.info();
    _broadcastStatus();

    final verified = await verifyAndStoreResultLine(
      stationId: stationId,
      rawLine: resultLine,
      actor: actor,
    );
    return verified;
  });

  /// Verifies a `RESULT <body> <hmac>` line and stores it in SQLite.
  Future<Map<String, Object?>> verifyAndStoreResultLine({
    required String stationId,
    required String rawLine,
    required String actor,
  }) async {
    final parsed = ResultVerifier.parseResultLine(rawLine);
    if (parsed == null) {
      throw const ApiHttpException(422, 'Result line is malformed.');
    }

    final station = await (db.select(
      db.stations,
    )..where((t) => t.stationId.equals(stationId))).getSingleOrNull();
    if (station == null) {
      throw ApiHttpException(404, "Station '$stationId' not found");
    }
    if (station.status == 'result_received') {
      throw const ApiHttpException(
        409,
        'A verified result has already been received for this station cycle.',
      );
    }

    final stationKey = await vault.openStationKey(
      station.keyEnc,
      stationId: stationId,
      cycleNo: station.cycleNo,
    );
    final voterRows = await (db.select(
      db.voters,
    )..where((t) => t.stationId.equals(stationId))).get();
    final candRows =
        await (db.select(db.candidates)
              ..where((t) => t.stationId.equals(stationId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final candNames = candRows.map((c) => c.name).toList();
    final refsSet = voterRows.map((v) => v.ref).toSet();

    final verification = await ResultVerifier.verify(
      stationKey: stationKey,
      enrolledVoterRefs: refsSet,
      candidateCount: candNames.length,
      expectedStationId: stationId,
      expectedCycleNo: station.cycleNo,
      body: parsed.body,
      macHex: parsed.macHex,
    );

    final receivedAt = _nowIso();
    final resultId = await db.rawSqlite.writeTransaction((tx) async {
      final res = await tx.get(
        'INSERT INTO results(station_id, received_at, body, mac, verified, '
        'issues, tallies, voted, refs, cycle_no, registered_count, '
        'candidate_names) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) '
        'RETURNING id',
        [
          stationId,
          receivedAt,
          parsed.body,
          parsed.macHex,
          if (verification.verified) 1 else 0,
          jsonEncode(verification.issues),
          jsonEncode(verification.tallies),
          verification.voted,
          jsonEncode(verification.refs),
          station.cycleNo,
          voterRows.length,
          jsonEncode(candNames),
        ],
      );
      final insertedId = res['id'] as int;

      if (verification.verified) {
        final unlockAt = DateTime.parse(receivedAt)
            .toUtc()
            .add(Duration(minutes: station.reuseDelayMinutes))
            .toIso8601String();
        await tx.execute(
          "UPDATE stations SET status = 'result_received', locked_at = ?, "
          'unlock_at = ? WHERE station_id = ?',
          [receivedAt, unlockAt, stationId],
        );
        await tx.execute(
          "UPDATE station_cycles SET status = 'result_received', "
          'completed_at = ?, registered_count = ?, candidate_names = ?, '
          'result_id = ?, reuse_delay_minutes = ? '
          'WHERE station_id = ? AND cycle_no = ?',
          [
            receivedAt,
            voterRows.length,
            jsonEncode(candNames),
            insertedId,
            station.reuseDelayMinutes,
            stationId,
            station.cycleNo,
          ],
        );
      }
      return insertedId;
    });

    await _appendAudit(
      actor,
      'result_received',
      '$stationId cycle=${station.cycleNo} '
          'verified=${verification.verified} result_id=$resultId',
    );

    return {
      'station_id': stationId,
      'cycle_no': station.cycleNo,
      'received_at': receivedAt,
      'verified': verification.verified,
      'issues': verification.issues,
      'voted': verification.voted,
      'voters_total': voterRows.length,
      'tallies': [
        for (var i = 0; i < verification.tallies.length; i++)
          {
            'position': i + 1,
            'name': i < candNames.length ? candNames[i] : 'Candidate ${i + 1}',
            'votes': verification.tallies[i],
          },
      ],
    };
  }

  /// Disconnects any active device and closes the internal event stream.
  Future<void> dispose() async {
    await _disconnectInternal();
    await _eventsController.close();
  }

  // ---------------- Helpers ----------------

  EvmDeviceClient _requireAuthenticatedClient() {
    final c = _client;
    if (c == null || !c.isConnected) {
      throw const ApiHttpException(
        409,
        'No EVM device is connected to the server serial port.',
      );
    }
    if (!c.isAuthenticated) {
      throw const ApiHttpException(
        409,
        'Device is connected in UNPAIRED or unauthenticated state. '
        'Pair/authenticate it first.',
      );
    }
    return c;
  }

  Future<Station> _requireEditableStation(String stationId) async {
    final station = await (db.select(
      db.stations,
    )..where((t) => t.stationId.equals(stationId))).getSingleOrNull();
    if (station == null) {
      throw ApiHttpException(404, "Station '$stationId' not found");
    }
    if (station.status == 'result_received') {
      throw const ApiHttpException(
        409,
        'This station is locked after a verified result. '
        'Wait for the unlock time.',
      );
    }
    if (station.manualLock) {
      throw const ApiHttpException(
        423,
        'This station is manually locked. Switch it to Unlocked first.',
      );
    }
    return station;
  }

  Future<T> _withLock<T>(
    String actor,
    String? stationId,
    Future<T> Function() fn,
  ) async {
    if (_busy) {
      throw const ApiHttpException(
        409,
        'Another serial device operation is currently in progress.',
      );
    }
    _busy = true;
    _currentActor = actor;
    _currentStationContext = stationId;
    _broadcastStatus();
    try {
      return await fn();
    } finally {
      _busy = false;
      _currentStationContext = null;
      _broadcastStatus();
    }
  }

  Future<void> _disconnectInternal() async {
    final c = _client;
    _client = null;
    _currentPort = null;
    if (c != null) {
      await c.disconnect();
    }
  }

  void _recordWireLog(String dir, String line) {
    final level = switch (dir) {
      'OUT' => 'device_out',
      'IN' => 'device_in',
      _ => 'info',
    };
    final msg = line.length > 500 ? line.substring(0, 500) : line;
    final now = _nowIso();

    unawaited(
      db
          .into(db.deviceLogs)
          .insert(
            DeviceLogsCompanion.insert(
              at: now,
              actor: _currentActor,
              stationId: Value(_currentStationContext),
              level: Value(level),
              message: msg,
            ),
          )
          .catchError((_) => 0),
    );

    if (!_eventsController.isClosed) {
      _eventsController.add({
        'type': 'log',
        'at': now,
        'level': level,
        'station_id': _currentStationContext,
        'message': msg,
      });
    }
  }

  void _broadcastEvent(String topic, String eventLine) {
    if (!_eventsController.isClosed) {
      _eventsController.add({
        'type': 'event',
        'topic': topic,
        'event': eventLine,
        'at': _nowIso(),
      });
    }
  }

  void _broadcastStatus() {
    if (!_eventsController.isClosed) {
      _eventsController.add({'type': 'status', ...statusSnapshot()});
    }
  }

  Future<void> _appendAudit(String actor, String event, String detail) async {
    await db.appendAudit(
      vault,
      at: _nowIso(),
      actor: actor,
      event: event,
      detail: detail,
    );
  }

  static String _nowIso() => DateTime.now().toUtc().toIso8601String();
}
