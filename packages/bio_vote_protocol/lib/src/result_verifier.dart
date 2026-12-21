import 'dart:convert';

import 'package:bio_vote_protocol/src/constants.dart';
import 'package:bio_vote_protocol/src/crypto_primitives.dart';

/// Verification outcome of a signed device `RESULT <body> <hmac>` message.
final class ResultVerification {
  /// Creates a [ResultVerification] outcome.
  const ResultVerification({
    required this.macOk,
    required this.issues,
    required this.tallies,
    required this.voted,
    required this.refs,
    required this.verified,
    this.cycleNo,
  });

  /// Whether the HMAC-SHA256 signature matched the station key.
  final bool macOk;

  /// List of signature, parsing, or invariant failures detected.
  final List<String> issues;

  /// Parsed per-candidate vote tallies.
  final List<int> tallies;

  /// Parsed total voted count.
  final int voted;

  /// Parsed list of voter references recorded as having voted.
  final List<String> refs;

  /// `true` when [macOk] is `true` and [issues] is empty.
  final bool verified;

  /// Optional station cycle number included in the payload.
  final int? cycleNo;

  /// Serializes this verification summary to a JSON map.
  Map<String, Object?> toJson() => {
    'mac_ok': macOk,
    'issues': issues,
    'tallies': tallies,
    'voted': voted,
    'refs': refs,
    'verified': verified,
    if (cycleNo != null) 'cycle_no': cycleNo,
  };
}

/// Verifies signed election results returned by the ESP32-S3 device.
final class ResultVerifier {
  ResultVerifier._();

  /// Verifies the HMAC-SHA256 signature and arithmetic/roster invariants of
  /// [body] and [macHex].
  ///
  /// Supports both `station=..;t=..;voted=..;refs=..` and cycle-scoped
  /// `station=..;cycle=..;t=..;voted=..;refs=..` result bodies.
  static Future<ResultVerification> verify({
    required List<int> stationKey,
    required Set<String> enrolledVoterRefs,
    required int candidateCount,
    required String expectedStationId,
    required String body,
    required String macHex,
    int? expectedCycleNo,
  }) async {
    final issues = <String>[];
    final expectedMac = await EvmCrypto.hmacSha256(
      stationKey,
      utf8.encode(body),
    );
    List<int> suppliedMac;
    var macOk = false;
    try {
      suppliedMac = EvmCrypto.hexToBytes(macHex.toLowerCase());
      macOk = EvmCrypto.constantTimeEquals(expectedMac, suppliedMac);
    } on FormatException {
      macOk = false;
    }

    if (!macOk) {
      issues.add(
        'Signature does not match: the result was altered, or it was not '
        'produced with this station key.',
      );
    }

    final fields = <String, String>{};
    for (final part in body.split(';')) {
      final eq = part.indexOf('=');
      if (eq > 0) {
        fields[part.substring(0, eq)] = part.substring(eq + 1);
      }
    }

    final tallies = <int>[];
    var voted = 0;
    var refs = <String>[];
    int? cycleNo;

    try {
      if (fields['station'] != expectedStationId) {
        issues.add(
          "Result is for station '${fields['station']}', "
          "expected '$expectedStationId'.",
        );
      }
      if (fields.containsKey('cycle')) {
        cycleNo = int.parse(fields['cycle']!);
        if (expectedCycleNo != null && cycleNo != expectedCycleNo) {
          issues.add(
            'Result is for cycle $cycleNo, expected cycle $expectedCycleNo.',
          );
        }
      }
      final rawTallies = fields['t'] ?? '';
      for (final tok in rawTallies.split(',')) {
        if (tok.isNotEmpty) {
          final parsed = int.parse(tok);
          if (parsed < 0) throw const FormatException('Negative tally');
          tallies.add(parsed);
        }
      }
      voted = int.parse(fields['voted'] ?? '');
      if (voted < 0) throw const FormatException('Negative voted count');
      final rawRefs = fields['refs'] ?? '';
      refs = rawRefs.split(',').where((r) => r.isNotEmpty).toList();
    } on FormatException {
      issues.add('Result text is malformed.');
      return ResultVerification(
        macOk: macOk,
        issues: issues,
        tallies: tallies,
        voted: voted,
        refs: refs,
        verified: false,
        cycleNo: cycleNo,
      );
    }

    if (tallies.length != candidateCount) {
      issues.add(
        'Result has ${tallies.length} tallies but the station has '
        '$candidateCount candidates.',
      );
    }
    final tallySum = tallies.fold<int>(0, (a, b) => a + b);
    if (tallySum != voted) {
      issues.add("Tallies add up to $tallySum but 'voted' says $voted.");
    }
    if (refs.length != voted) {
      issues.add(
        '${refs.length} voters are listed as having voted '
        "but 'voted' says $voted.",
      );
    }
    if (refs.toSet().length != refs.length) {
      issues.add('A voter is listed more than once.');
    }
    final unknown =
        refs.where((r) => !enrolledVoterRefs.contains(r)).toSet().toList()
          ..sort();
    if (unknown.isNotEmpty) {
      issues.add('Voters not enrolled at this station: ${unknown.join(', ')}');
    }

    return ResultVerification(
      macOk: macOk,
      issues: issues,
      tallies: tallies,
      voted: voted,
      refs: refs,
      verified: macOk && issues.isEmpty,
      cycleNo: cycleNo,
    );
  }

  /// Parses a raw `RESULT <body> <hmac>` wire line into `(body, macHex)`
  /// or returns `null` if malformed.
  static ({String body, String macHex})? parseResultLine(String line) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('RESULT ')) return null;
    final rest = trimmed.substring('RESULT '.length);
    final lastSpace = rest.lastIndexOf(' ');
    if (lastSpace <= 0) return null;
    final body = rest.substring(0, lastSpace);
    final macHex = rest.substring(lastSpace + 1);
    if (!EvmLimits.hex64Regex.hasMatch(macHex)) return null;
    return (body: body, macHex: macHex.toLowerCase());
  }
}
