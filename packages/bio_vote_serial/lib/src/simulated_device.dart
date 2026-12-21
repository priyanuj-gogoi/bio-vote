import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bio_vote_protocol/bio_vote_protocol.dart';

import 'package:bio_vote_serial/src/serial_transport.dart';

/// Deterministic virtual ESP32-S3 + R307 + Toit firmware simulator implementing
/// the Bio-Vote serial protocol (E2EE handshake, flash vault, voting).
final class SimulatedEvmDevice implements SerialLineTransport {
  /// Creates a simulated ESP32-S3 device on [portName].
  SimulatedEvmDevice({
    this.portName = 'SIM-COM1',
    String? deviceId,
    this.deviceMasterKey,
    this.sensorOk = true,
    this.corrupt = false,
  }) : deviceId =
           deviceId ?? (deviceMasterKey == null ? 'UNPAIRED' : 'EVM-S3-SIM01'),
       state = deviceMasterKey == null
           ? DeviceState.unpaired
           : DeviceState.empty;

  @override
  final String portName;

  /// Simulated device identifier (`UNPAIRED` until paired).
  String deviceId;

  /// 32-byte Device Master Key if paired.
  Uint8List? deviceMasterKey;

  /// Current simulated lifecycle state.
  DeviceState state;

  /// Whether the simulated R307 sensor reports healthy status.
  bool sensorOk;

  /// Whether the simulated flash vault reports boot corruption.
  bool corrupt;

  /// Active station identifier loaded onto the simulator.
  var stationId = '';

  /// Active station cycle number loaded onto the simulator.
  var cycleNo = 1;

  /// Configured candidate names (`2..3`).
  final List<String> candidates = [];

  /// Enrolled voters loaded onto the simulator.
  final List<({String ref, Uint8List template})> voters = [];

  /// Zero-based indices of voters who have cast a simulated vote.
  final Set<int> votedIndices = {};

  /// Per-candidate vote tallies.
  final List<int> tallies = [];

  /// Active 32-byte station signing/closing key.
  Uint8List? stationKey;
  Uint8List? _dupCandidate;

  /// Optional scriptable templates returned sequentially by `ENROLL`.
  final List<Uint8List> scriptedEnrollTemplates = [];

  final _rxController = StreamController<String>.broadcast();

  var _open = false;
  Uint8List? _pendingServerNonce;
  Uint8List? _pendingDeviceNonce;
  EvmSecureChannelCodec? _codec;

  @override
  bool get isOpen => _open;

  @override
  Stream<String> get lines => _rxController.stream;

  @override
  Future<void> open() async {
    _open = true;
    _codec = null;
    _pendingServerNonce = null;
    _pendingDeviceNonce = null;
  }

  @override
  Future<void> pulseReset() async {}

  @override
  Future<void> close() async {
    _open = false;
    _codec = null;
  }

  /// Simulates a voter authenticating via R307 and casting a vote on buttons
  /// 1..3.
  void castSimulatedVote({
    required String voterRef,
    required int candidateIndex,
  }) {
    if (state != DeviceState.voting) {
      throw StateError('Device is not in VOTING state');
    }
    if (candidateIndex < 0 || candidateIndex >= candidates.length) {
      throw RangeError.index(candidateIndex, candidates, 'candidateIndex');
    }
    final idx = voters.indexWhere((v) => v.ref == voterRef);
    if (idx < 0) throw ArgumentError('Unknown voter $voterRef');
    if (votedIndices.contains(idx)) {
      throw StateError('Voter $voterRef already voted');
    }
    votedIndices.add(idx);
    tallies[candidateIndex]++;
  }

  @override
  Future<void> writeLine(String line) async {
    if (!_open) throw StateError('Simulated port closed');
    final trimmed = line.trim();
    if (trimmed.isEmpty) return;

    // Schedule processing asynchronously to mimic UART turn-around
    scheduleMicrotask(() => _processIncoming(trimmed));
  }

  Future<void> _processIncoming(String raw) async {
    if (raw.startsWith('SEC ')) {
      final codec = _codec;
      if (codec == null) {
        _emitPlain('ERR not_authenticated');
        return;
      }
      try {
        final plain = await codec.decodeLine(raw);
        await _handleCommand(plain, encryptedChannel: true);
      } on Object {
        _emitPlain('ERR sec_frame_invalid');
      }
      return;
    }

    await _handleCommand(raw, encryptedChannel: false);
  }

  Future<void> _handleCommand(
    String line, {
    required bool encryptedChannel,
  }) async {
    final spaceIdx = line.indexOf(' ');
    final cmd = spaceIdx < 0 ? line : line.substring(0, spaceIdx);
    final args = spaceIdx < 0 ? '' : line.substring(spaceIdx + 1);

    if (!encryptedChannel) {
      switch (cmd) {
        case 'PING':
          const fw = EvmLimits.firmwareVersion;
          const proto = EvmLimits.protocolVersion;
          _emitPlain(
            'OK BIOVOTE fw=$fw proto=$proto '
            'device=$deviceId state=${state.wireName} auth_required=1',
          );
          return;
        case 'PAIR_BEGIN':
          if (deviceMasterKey != null || state != DeviceState.unpaired) {
            _emitPlain('ERR already_paired');
            return;
          }
          final parts = args.split(' ');
          if (parts.length != 2 ||
              !EvmLimits.stationIdRegex.hasMatch(parts[0]) ||
              !EvmLimits.hex64Regex.hasMatch(parts[1])) {
            _emitPlain('ERR bad_args');
            return;
          }
          _emitPlain('EVT confirm_pairing_button');
          deviceId = parts[0];
          deviceMasterKey = EvmCrypto.hexToBytes(parts[1]);
          state = DeviceState.empty;
          _emitPlain('OK paired device=$deviceId');
          return;
        case 'HELLO':
          if (deviceMasterKey == null) {
            _emitPlain('ERR unpaired');
            return;
          }
          if (!EvmLimits.hex64Regex.hasMatch(args)) {
            _emitPlain('ERR bad_nonce');
            return;
          }
          _pendingServerNonce = EvmCrypto.hexToBytes(args);
          _pendingDeviceNonce = EvmCrypto.randomBytes(32);
          final derived = await EvmSessionKeys.derive(
            deviceId: deviceId,
            deviceMasterKey: deviceMasterKey!,
            serverNonce: _pendingServerNonce!,
            deviceNonce: _pendingDeviceNonce!,
          );
          final ndHex = EvmCrypto.bytesToHex(_pendingDeviceNonce!);
          _emitPlain('CHALLENGE $deviceId $ndHex ${derived.deviceProofHex}');
          return;
        case 'AUTH':
          if (deviceMasterKey == null ||
              _pendingServerNonce == null ||
              _pendingDeviceNonce == null) {
            _emitPlain('ERR auth_state');
            return;
          }
          if (!EvmLimits.hex64Regex.hasMatch(args)) {
            _emitPlain('ERR bad_proof');
            return;
          }
          final derived = await EvmSessionKeys.derive(
            deviceId: deviceId,
            deviceMasterKey: deviceMasterKey!,
            serverNonce: _pendingServerNonce!,
            deviceNonce: _pendingDeviceNonce!,
          );
          final supplied = EvmCrypto.hexToBytes(args);
          final expected = EvmCrypto.hexToBytes(derived.serverProofHex);
          if (!EvmCrypto.constantTimeEquals(supplied, expected)) {
            _emitPlain('ERR auth_failed');
            return;
          }
          _codec = EvmSecureChannelCodec.device(derived.keys);
          _pendingServerNonce = null;
          _pendingDeviceNonce = null;
          const proto = EvmLimits.protocolVersion;
          _emitPlain(
            'OK authenticated proto=$proto device=$deviceId '
            'state=${state.wireName}',
          );
          return;
        default:
          _emitPlain('ERR auth_required');
          return;
      }
    }

    // Encrypted channel commands
    switch (cmd) {
      case 'PING':
        const fw = EvmLimits.firmwareVersion;
        const proto = EvmLimits.protocolVersion;
        await _emitEnc(
          'OK BIOVOTE fw=$fw proto=$proto '
          'device=$deviceId state=${state.wireName}',
        );
        return;
      case 'INFO':
        const fw = EvmLimits.firmwareVersion;
        const proto = EvmLimits.protocolVersion;
        await _emitEnc(
          'OK fw=$fw proto=$proto '
          'device=$deviceId state=${state.wireName} '
          'station=${stationId.isEmpty ? '-' : stationId} '
          'voters=${voters.length} candidates=${candidates.length} '
          'voted=${votedIndices.length} key=${stationKey != null ? 1 : 0} '
          'sensor=${sensorOk ? 1 : 0} corrupt=${corrupt ? 1 : 0}',
        );
        return;
      case 'CLOSE':
        if (state != DeviceState.voting) {
          await _emitEnc('ERR not_voting');
          return;
        }
        if (!EvmLimits.hex64Regex.hasMatch(args)) {
          await _emitEnc('ERR bad_key');
          return;
        }
        final k = EvmCrypto.hexToBytes(args);
        if (stationKey == null ||
            !EvmCrypto.constantTimeEquals(k, stationKey!)) {
          await _emitEnc('ERR wrong_key');
          return;
        }
        state = DeviceState.closed;
        await _emitEnc('OK closed');
        return;
    }

    if (state == DeviceState.voting && !corrupt) {
      await _emitEnc('ERR busy_voting');
      return;
    }

    switch (cmd) {
      case 'ENROLL':
        if (!sensorOk) {
          await _emitEnc('ERR sensor_not_ready');
          return;
        }
        await _emitEnc('EVT place_finger_1');
        await _emitEnc('EVT remove_finger');
        await _emitEnc('EVT place_finger_2');
        await _emitEnc('EVT remove_finger');
        await _emitEnc('EVT verify_place_finger');
        final tmpl = scriptedEnrollTemplates.isNotEmpty
            ? scriptedEnrollTemplates.removeAt(0)
            : EvmCrypto.randomBytes(EvmLimits.templateBytes);
        await _emitEnc('TEMPLATE ${EvmCrypto.bytesToHex(tmpl)}');
        await _emitEnc('OK enrolled score=142');
        return;

      case 'DUP_SET':
        if (!sensorOk) {
          await _emitEnc('ERR sensor_not_ready');
          return;
        }
        final parsed = EvmLimits.parseAndValidateTemplateHex(args);
        if (parsed == null) {
          await _emitEnc('ERR bad_template');
          return;
        }
        _dupCandidate = Uint8List.fromList(parsed);
        await _emitEnc('OK duplicate_candidate_ready');
        return;

      case 'DUP_COMPARE':
        if (!sensorOk) {
          await _emitEnc('ERR sensor_not_ready');
          return;
        }
        if (_dupCandidate == null) {
          await _emitEnc('ERR duplicate_candidate_missing');
          return;
        }
        final other = EvmLimits.parseAndValidateTemplateHex(args);
        if (other == null) {
          await _emitEnc('ERR bad_template');
          return;
        }
        final same = EvmCrypto.constantTimeEquals(_dupCandidate!, other);
        await _emitEnc('OK duplicate=${same ? 1 : 0} score=${same ? 180 : 12}');
        return;

      case 'DUP_CLEAR':
        _dupCandidate = null;
        await _emitEnc('OK duplicate_candidate_cleared');
        return;

      case 'STATION_BEGIN':
        if (state == DeviceState.closed) {
          await _emitEnc('ERR closed_wipe_first');
          return;
        }
        final sp = args.split(' ');
        final sid = sp[0];
        final cyc = sp.length > 1 ? int.tryParse(sp[1]) ?? 1 : 1;
        if (!EvmLimits.stationIdRegex.hasMatch(sid)) {
          await _emitEnc('ERR bad_station_id');
          return;
        }
        _wipeStationOnly();
        stationId = sid;
        cycleNo = cyc;
        state = DeviceState.loading;
        await _emitEnc('OK station_begun');
        return;

      case 'VOTER_ADD':
        if (state != DeviceState.loading) {
          await _emitEnc('ERR not_loading');
          return;
        }
        final sp = args.indexOf(' ');
        if (sp <= 0) {
          await _emitEnc('ERR bad_args');
          return;
        }
        final ref = args.substring(0, sp);
        final hex = args.substring(sp + 1);
        if (!EvmLimits.voterRefRegex.hasMatch(ref)) {
          await _emitEnc('ERR bad_ref');
          return;
        }
        final tmpl = EvmLimits.parseAndValidateTemplateHex(hex);
        if (tmpl == null) {
          await _emitEnc('ERR bad_template');
          return;
        }
        if (voters.length >= EvmLimits.maxVotersPerStation ||
            voters.any((v) => v.ref == ref)) {
          await _emitEnc('ERR add_failed_full_or_duplicate');
          return;
        }
        voters.add((ref: ref, template: Uint8List.fromList(tmpl)));
        await _emitEnc('OK voter_added index=${voters.length - 1}');
        return;

      case 'CANDS':
        if (state != DeviceState.loading) {
          await _emitEnc('ERR not_loading');
          return;
        }
        final names = args.split('|');
        if (names.length < EvmLimits.minCandidates ||
            names.length > EvmLimits.maxCandidates ||
            names.any((n) => EvmLimits.validateCandidateName(n) == null)) {
          await _emitEnc('ERR bad_candidates');
          return;
        }
        candidates
          ..clear()
          ..addAll(names);
        tallies
          ..clear()
          ..addAll(List<int>.filled(names.length, 0));
        await _emitEnc('OK candidates=${names.length}');
        return;

      case 'STATION_COMMIT':
        if (state != DeviceState.loading) {
          await _emitEnc('ERR not_loading');
          return;
        }
        if (!EvmLimits.hex64Regex.hasMatch(args)) {
          await _emitEnc('ERR bad_key');
          return;
        }
        if (voters.isEmpty) {
          await _emitEnc('ERR no_voters');
          return;
        }
        if (candidates.length < 2) {
          await _emitEnc('ERR no_candidates');
          return;
        }
        stationKey = EvmCrypto.hexToBytes(args);
        state = DeviceState.provisioned;
        await _emitEnc('OK provisioned');
        return;

      case 'BENCH':
        if (corrupt) {
          await _emitEnc('ERR vault_corrupt');
          return;
        }
        if (voters.isEmpty) {
          await _emitEnc('ERR no_voters');
          return;
        }
        if (!sensorOk) {
          await _emitEnc('ERR sensor_not_ready');
          return;
        }
        await _emitEnc(
          'OK bench voters=${voters.length} total_ms=${voters.length * 14} '
          'per_voter_ms=14 result=match ref=${voters.first.ref} score=135',
        );
        return;

      case 'START':
        if (corrupt) {
          await _emitEnc('ERR vault_corrupt');
          return;
        }
        if (state != DeviceState.provisioned) {
          await _emitEnc('ERR not_provisioned');
          return;
        }
        state = DeviceState.voting;
        await _emitEnc('OK voting_started');
        return;

      case 'RESULT':
        if (corrupt) {
          await _emitEnc('ERR vault_corrupt');
          return;
        }
        if (state != DeviceState.closed) {
          await _emitEnc('ERR not_closed');
          return;
        }
        if (stationKey == null) {
          await _emitEnc('ERR no_key');
          return;
        }
        final votedRefs = <String>[];
        for (var i = 0; i < voters.length; i++) {
          if (votedIndices.contains(i)) {
            votedRefs.add(voters[i].ref);
          }
        }
        final body =
            'station=$stationId;cycle=$cycleNo;t=${tallies.join(',')};'
            'voted=${votedIndices.length};refs=${votedRefs.join(',')}';
        final mac = await EvmCrypto.hmacSha256Hex(
          stationKey!,
          utf8.encode(body),
        );
        await _emitEnc('RESULT $body $mac');
        return;

      case 'WIPE':
        if (args != 'YES') {
          await _emitEnc('ERR type_WIPE_YES');
          return;
        }
        _wipeStationOnly();
        state = DeviceState.empty;
        await _emitEnc('OK wiped');
        return;

      default:
        await _emitEnc('ERR unknown_command');
    }
  }

  void _wipeStationOnly() {
    stationId = '';
    cycleNo = 1;
    candidates.clear();
    voters.clear();
    votedIndices.clear();
    tallies.clear();
    stationKey = null;
    _dupCandidate = null;
    corrupt = false;
  }

  void _emitPlain(String line) {
    if (!_rxController.isClosed) _rxController.add(line);
  }

  Future<void> _emitEnc(String line) async {
    final wire = await _codec!.encodeLine(line);
    if (!_rxController.isClosed) _rxController.add(wire);
  }
}
