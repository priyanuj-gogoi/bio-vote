import 'package:drift/drift.dart';

/// Polling stations configured in the election server.
class Stations extends Table {
  /// Short unique station identifier (e.g. `ST01`).
  TextColumn get stationId => text().named('station_id')();

  /// Human-readable station display name.
  TextColumn get name => text()();

  /// AES-256-GCM sealed 32-byte station signing key for the active cycle.
  BlobColumn get keyEnc => blob().named('key_enc')();

  /// Lifecycle status (`draft`, `loaded`, or `result_received`).
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// UTC ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// UTC ISO-8601 timestamp when the station was last loaded to a device.
  TextColumn get loadedAt => text().named('loaded_at').nullable()();

  /// Minimum waiting period in minutes before unlocking a completed station.
  IntColumn get reuseDelayMinutes =>
      integer().named('reuse_delay_minutes').withDefault(const Constant(60))();

  /// UTC ISO-8601 timestamp when locked after a verified result.
  TextColumn get lockedAt => text().named('locked_at').nullable()();

  /// UTC ISO-8601 timestamp after which the station may be unlocked.
  TextColumn get unlockAt => text().named('unlock_at').nullable()();

  /// Monotonically increasing election cycle number for this station.
  IntColumn get cycleNo =>
      integer().named('cycle_no').withDefault(const Constant(1))();

  /// Whether an administrator manually locked this station from editing.
  BoolColumn get manualLock =>
      boolean().named('manual_lock').withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {stationId};
}

/// Candidates assigned to a polling station (mapped to hardware buttons 1–3).
class Candidates extends Table {
  /// Foreign station identifier.
  TextColumn get stationId => text().named('station_id')();

  /// 1-based button position (`1`..`3`).
  IntColumn get position => integer()();

  /// Candidate display name (1–19 printable ASCII chars, no `|`).
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {stationId, position};
}

/// Registered voters and their AES-256-GCM sealed fingerprint templates.
class Voters extends Table {
  /// Assigned polling station identifier.
  TextColumn get stationId => text().named('station_id')();

  /// Station-local voter reference (`V001`..`V064`).
  TextColumn get ref => text()();

  /// Voter full name.
  TextColumn get name => text()();

  /// Globally unique external voter ID (e.g. EPIC number).
  TextColumn get voterId => text().named('voter_id').unique()();

  /// Optional date of birth string.
  TextColumn get dob => text().nullable()();

  /// Optional gender string.
  TextColumn get gender => text().nullable()();

  /// AES-256-GCM sealed 768-byte R307 fingerprint template.
  BlobColumn get templateEnc => blob().named('template_enc')();

  /// UTC ISO-8601 enrollment timestamp.
  TextColumn get enrolledAt => text().named('enrolled_at')();

  @override
  Set<Column<Object>> get primaryKey => {stationId, ref};
}

/// Signed and verified election result submissions from EVM devices.
class Results extends Table {
  /// Auto-incrementing result row ID.
  IntColumn get id => integer().autoIncrement()();

  /// Station identifier that produced this result.
  TextColumn get stationId => text().named('station_id')();

  /// UTC ISO-8601 timestamp when the result was received.
  TextColumn get receivedAt => text().named('received_at')();

  /// Raw semicolon-delimited result payload string.
  TextColumn get body => text()();

  /// Hex-encoded HMAC-SHA256 tag over [body].
  TextColumn get mac => text()();

  /// Whether HMAC verification and all roster/arithmetic checks passed.
  BoolColumn get verified => boolean()();

  /// JSON-encoded list of verification failure descriptions.
  TextColumn get issues => text()();

  /// JSON-encoded list of per-candidate vote counts.
  TextColumn get tallies => text()();

  /// Total votes cast in this result.
  IntColumn get voted => integer()();

  /// JSON-encoded list of voter references who voted.
  TextColumn get refs => text()();

  /// Election cycle number this result belongs to.
  IntColumn get cycleNo =>
      integer().named('cycle_no').withDefault(const Constant(1))();

  /// Total registered voters at the time the result was recorded.
  IntColumn get registeredCount =>
      integer().named('registered_count').withDefault(const Constant(0))();

  /// JSON-encoded snapshot of candidate names at result collection time.
  TextColumn get candidateNames =>
      text().named('candidate_names').withDefault(const Constant('[]'))();
}

/// Tamper-evident hash-chained and HMAC-signed audit log entries.
@DataClassName('AuditEntry')
class AuditEntries extends Table {
  @override
  String get tableName => 'audit';

  /// Auto-incrementing audit sequence ID.
  IntColumn get id => integer().autoIncrement()();

  /// UTC ISO-8601 timestamp of the audited action.
  TextColumn get at => text()();

  /// Username or system actor that triggered the event.
  TextColumn get actor => text().withDefault(const Constant('system'))();

  /// Event category identifier.
  TextColumn get event => text()();

  /// Event metadata/details.
  TextColumn get detail => text()();

  /// SHA-256 hex digest of the preceding audit entry (`0` * 64 for row 1).
  TextColumn get prevHash => text().named('prev_hash')();

  /// SHA-256 hex digest linking [prevHash] and this row's payload.
  TextColumn get entryHash => text().named('entry_hash')();

  /// HMAC-SHA256 hex tag authenticating [entryHash].
  TextColumn get entryMac => text().named('entry_mac')();
}

/// Persisted redacted serial traffic and operational logs.
class DeviceLogs extends Table {
  @override
  String get tableName => 'device_logs';

  /// Auto-incrementing log row ID.
  IntColumn get id => integer().autoIncrement()();

  /// UTC ISO-8601 timestamp of the log entry.
  TextColumn get at => text()();

  /// Staff username active during the operation.
  TextColumn get actor => text()();

  /// Optional station identifier associated with the operation.
  TextColumn get stationId => text().named('station_id').nullable()();

  /// Log direction/severity level (e.g. `OUT`, `IN`, `SYS`).
  TextColumn get level => text().withDefault(const Constant('info'))();

  /// Redacted log message.
  TextColumn get message => text()();
}

/// Staff user accounts secured with Argon2id password hashes.
class Users extends Table {
  /// Unique lowercase staff username.
  TextColumn get username => text()();

  /// PHC-formatted Argon2id password hash.
  TextColumn get passwordPhc => text().named('password_phc')();

  /// Assigned RBAC role identifier.
  TextColumn get role => text()();

  /// Whether the account is enabled for login.
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();

  /// UTC ISO-8601 account creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// UTC ISO-8601 last update timestamp.
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {username};
}

/// Active and revoked bearer session tokens (stored as SHA-256 digests).
class AuthSessions extends Table {
  @override
  String get tableName => 'auth_sessions';

  /// SHA-256 hex hash of the client session token.
  TextColumn get tokenHash => text().named('token_hash')();

  /// Owning username referencing [Users.username].
  TextColumn get username => text().references(Users, #username)();

  /// UTC ISO-8601 creation timestamp.
  TextColumn get createdAt => text().named('created_at')();

  /// UTC ISO-8601 expiration timestamp.
  TextColumn get expiresAt => text().named('expires_at')();

  /// UTC ISO-8601 revocation timestamp, or `null` if active.
  TextColumn get revokedAt => text().named('revoked_at').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {tokenHash};
}

/// Singleton metadata tracking global biometric registry revisions.
@DataClassName('BiometricRegistryMetaRow')
class BiometricRegistryMeta extends Table {
  @override
  String get tableName => 'biometric_registry_meta';

  /// Singleton primary key (`1`).
  IntColumn get singleton => integer()();

  /// Monotonically incremented revision for duplicate-check concurrency.
  IntColumn get revision => integer()();

  @override
  Set<Column<Object>> get primaryKey => {singleton};
}

/// Per-cycle lifecycle and key history for each polling station.
class StationCycles extends Table {
  @override
  String get tableName => 'station_cycles';

  /// Foreign station identifier.
  TextColumn get stationId => text().named('station_id')();

  /// 1-based cycle number.
  IntColumn get cycleNo => integer().named('cycle_no')();

  /// UTC ISO-8601 timestamp when the cycle opened.
  TextColumn get openedAt => text().named('opened_at')();

  /// UTC ISO-8601 timestamp when a verified result closed the cycle.
  TextColumn get completedAt => text().named('completed_at').nullable()();

  /// UTC ISO-8601 timestamp when the cycle was archived.
  TextColumn get archivedAt => text().named('archived_at').nullable()();

  /// Cycle lifecycle status (`draft`, `loaded`, `result_received`, `archived`).
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// Registered voter count in this cycle.
  IntColumn get registeredCount =>
      integer().named('registered_count').withDefault(const Constant(0))();

  /// JSON-encoded candidate names for this cycle.
  TextColumn get candidateNames =>
      text().named('candidate_names').withDefault(const Constant('[]'))();

  /// Associated [Results.id] when completed.
  IntColumn get resultId => integer().named('result_id').nullable()();

  /// Configured reuse delay in minutes for this cycle.
  IntColumn get reuseDelayMinutes =>
      integer().named('reuse_delay_minutes').withDefault(const Constant(60))();

  /// AES-256-GCM sealed 32-byte station key for this cycle.
  BlobColumn get keyEnc => blob().named('key_enc').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {stationId, cycleNo};
}

/// Historical voter snapshots archived when a station advances to a new cycle.
class ArchivedVoters extends Table {
  @override
  String get tableName => 'archived_voters';

  /// Station identifier.
  TextColumn get stationId => text().named('station_id')();

  /// Cycle number from which the voter was archived.
  IntColumn get cycleNo => integer().named('cycle_no')();

  /// Station-local voter reference.
  TextColumn get ref => text()();

  /// Voter full name.
  TextColumn get name => text()();

  /// External voter identifier.
  TextColumn get voterId => text().named('voter_id')();

  /// Optional date of birth string.
  TextColumn get dob => text().nullable()();

  /// Optional gender string.
  TextColumn get gender => text().nullable()();

  /// Sealed fingerprint template carried over into the archive.
  BlobColumn get templateEnc => blob().named('template_enc')();

  /// Original enrollment timestamp.
  TextColumn get enrolledAt => text().named('enrolled_at')();

  /// UTC ISO-8601 archival timestamp.
  TextColumn get archivedAt => text().named('archived_at')();

  @override
  Set<Column<Object>> get primaryKey => {stationId, cycleNo, ref};
}

/// Historical candidate snapshots archived per station cycle.
class ArchivedCandidates extends Table {
  @override
  String get tableName => 'archived_candidates';

  /// Station identifier.
  TextColumn get stationId => text().named('station_id')();

  /// Archived cycle number.
  IntColumn get cycleNo => integer().named('cycle_no')();

  /// 1-based candidate button position.
  IntColumn get position => integer()();

  /// Candidate name.
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {stationId, cycleNo, position};
}

/// Hardware ESP32-S3 devices paired to this server via physical confirmation.
class PairedDevices extends Table {
  @override
  String get tableName => 'paired_devices';

  /// Unique paired device identifier.
  TextColumn get deviceId => text().named('device_id')();

  /// AES-256-GCM sealed 32-byte Device Master Key (`dmk`).
  BlobColumn get keyEnc => blob().named('key_enc')();

  /// UTC ISO-8601 pairing timestamp.
  TextColumn get pairedAt => text().named('paired_at')();

  /// Username of the administrator who paired the device.
  TextColumn get pairedBy => text().named('paired_by')();

  /// UTC ISO-8601 timestamp of the last authenticated connection.
  TextColumn get lastSeenAt => text().named('last_seen_at').nullable()();

  /// Last host serial port observed for this device.
  TextColumn get lastPort => text().named('last_port').nullable()();

  /// Whether an administrator has revoked trust for this device.
  BoolColumn get isRevoked =>
      boolean().named('is_revoked').withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {deviceId};
}
