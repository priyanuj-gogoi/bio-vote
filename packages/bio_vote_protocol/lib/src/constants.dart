/// Shared hardware and protocol limits for Bio-Vote.
final class EvmLimits {
  EvmLimits._();

  /// Firmware version string reported by the ESP32-S3 device.
  static const firmwareVersion = '1.0.0';

  /// Wire protocol version integer reported by the ESP32-S3 device.
  static const protocolVersion = 1;

  /// Maximum voters permitted per polling station.
  static const maxVotersPerStation = 64;

  /// Minimum candidates required per polling station.
  static const minCandidates = 2;

  /// Maximum candidates supported per polling station (3 physical buttons).
  static const maxCandidates = 3;

  /// Fixed byte length of an R307 optical fingerprint template.
  static const templateBytes = 768;

  /// Fixed hex-character length of an encoded R307 template (1536).
  static const int templateHexLength = templateBytes * 2;

  /// Minimum distinct byte values required to reject blank/degenerate scans.
  static const minDistinctTemplateBytes = 20;

  /// Fixed byte length of 256-bit keys (`DMK`, `station_key`, `master.key`).
  static const keyBytes = 32;

  /// Fixed hex-character length of a 256-bit key (64).
  static const int keyHexLength = keyBytes * 2;

  /// Byte length of ephemeral challenge-response nonces.
  static const nonceBytes = 32;

  /// AES-256-CBC initialization vector byte length.
  static const ivBytes = 16;

  /// Minimum R307 matching score accepted for enrollment and voting.
  static const matchMinScore = 50;

  /// Maximum ASCII character length of a candidate display name.
  static const candidateNameMaxLength = 19;

  /// Pattern validating station, device, and short identifiers (1–15 chars).
  static final stationIdRegex = RegExp(r'^[A-Za-z0-9_-]{1,15}$');

  /// Pattern validating station-local voter references (1–15 chars).
  static final voterRefRegex = RegExp(r'^[A-Za-z0-9_-]{1,15}$');

  /// Pattern validating external voter IDs (1–30 chars).
  static final voterIdRegex = RegExp(r'^[A-Za-z0-9/_-]{1,30}$');

  /// Pattern validating a 64-character hex string (32 bytes).
  static final hex64Regex = RegExp(r'^[0-9a-fA-F]{64}$');

  /// Pattern validating non-empty hexadecimal strings.
  static final hexRegex = RegExp(r'^[0-9a-fA-F]+$');

  /// Validates a candidate name: 1..19 printable ASCII chars, no `|`.
  static String? validateCandidateName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > candidateNameMaxLength) {
      return null;
    }
    for (final code in trimmed.codeUnits) {
      if (code < 32 || code > 126 || code == 124 /* '|' */ ) {
        return null;
      }
    }
    return trimmed;
  }

  /// Validates a 768-byte (1536-hex-char) R307 fingerprint template.
  static List<int>? parseAndValidateTemplateHex(String rawHex) {
    final clean = rawHex.trim();
    if (clean.length != templateHexLength || !hexRegex.hasMatch(clean)) {
      return null;
    }
    final bytes = <int>[];
    for (var i = 0; i < clean.length; i += 2) {
      bytes.add(int.parse(clean.substring(i, i + 2), radix: 16));
    }
    if (bytes.toSet().length < minDistinctTemplateBytes) {
      return null;
    }
    return bytes;
  }
}

/// Lifecycle states persisted in the ESP32-S3 flash vault.
enum DeviceState {
  /// Device has not yet been paired with a host DMK.
  unpaired('UNPAIRED'),

  /// Device is paired and holds no station data.
  empty('EMPTY'),

  /// Station provisioning is in progress.
  loading('LOADING'),

  /// Station roster, candidates, and signing key are committed to flash.
  provisioned('PROVISIONED'),

  /// Standalone polling is active on the device.
  voting('VOTING'),

  /// Election closed; signed result is ready for collection.
  closed('CLOSED');

  const DeviceState(this.wireName);

  /// Uppercase protocol state token emitted on serial.
  final String wireName;

  /// Parses a wire state token [raw] into its [DeviceState] enum value.
  static DeviceState fromWire(String raw) => switch (raw.toUpperCase()) {
    'UNPAIRED' => DeviceState.unpaired,
    'EMPTY' => DeviceState.empty,
    'LOADING' => DeviceState.loading,
    'PROVISIONED' => DeviceState.provisioned,
    'VOTING' => DeviceState.voting,
    'CLOSED' => DeviceState.closed,
    _ => throw FormatException('Unknown device state: $raw'),
  };
}
