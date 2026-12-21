import 'dart:convert';

import 'package:bio_vote/src/db/tables.dart';
import 'package:bio_vote_protocol/bio_vote_protocol.dart';
import 'package:drift/drift.dart';
import 'package:drift_sqlite_async/drift_sqlite_async.dart';
import 'package:sqlite_async/sqlite_async.dart';

part 'database.g.dart';

/// Drift database definition for Bio-Vote server persistence.
@DriftDatabase(
  tables: [
    Stations,
    Candidates,
    Voters,
    Results,
    AuditEntries,
    DeviceLogs,
    Users,
    AuthSessions,
    BiometricRegistryMeta,
    StationCycles,
    ArchivedVoters,
    ArchivedCandidates,
    PairedDevices,
  ],
)
class EvmDatabase extends _$EvmDatabase {
  EvmDatabase._(this.rawSqlite) : super(SqliteAsyncDriftConnection(rawSqlite));

  /// Underlying `sqlite_async` connection pool.
  final SqliteDatabase rawSqlite;

  /// Opens a WAL-mode `sqlite_async` database at [path] wrapped with Drift.
  static Future<EvmDatabase> open(String path) async {
    final sqlite = SqliteDatabase(path: path);
    await sqlite.initialize();
    final db = EvmDatabase._(sqlite);
    await db.ensureInitialized();
    return db;
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_device_logs_at ON device_logs(id DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_auth_sessions_username '
        'ON auth_sessions(username)',
      );
      await into(biometricRegistryMeta).insertOnConflictUpdate(
        BiometricRegistryMetaCompanion.insert(
          singleton: const Value(1),
          revision: 0,
        ),
      );
    },
  );

  /// Ensures Drift runs `onCreate` and creates singleton metadata rows.
  Future<void> ensureInitialized() async {
    await select(biometricRegistryMeta).getSingleOrNull();
    final meta = await (select(
      biometricRegistryMeta,
    )..where((t) => t.singleton.equals(1))).getSingleOrNull();
    if (meta == null) {
      await into(biometricRegistryMeta).insert(
        BiometricRegistryMetaCompanion.insert(
          singleton: const Value(1),
          revision: 0,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  /// Appends a tamper-evident hash-chained and HMAC-signed audit log entry.
  ///
  /// Uses Drift's `transaction`, backed by `sqlite_async.writeTransaction`.
  Future<void> appendAudit(
    ServerVault vault, {
    required String at,
    required String actor,
    required String event,
    required String detail,
  }) async {
    await transaction(() async {
      final prev =
          await (select(auditEntries)
                ..orderBy([(t) => OrderingTerm.desc(t.id)])
                ..limit(1))
              .getSingleOrNull();
      final prevHash = prev?.entryHash ?? ('0' * 64);
      final payload = '$prevHash|$at|$actor|$event|$detail';
      final entryHash = await EvmCrypto.sha256Hex(utf8.encode(payload));
      final entryMac = await vault.signAuditHash(entryHash);

      await into(auditEntries).insert(
        AuditEntriesCompanion.insert(
          at: at,
          actor: Value(actor),
          event: event,
          detail: detail,
          prevHash: prevHash,
          entryHash: entryHash,
          entryMac: entryMac,
        ),
      );
    });
  }

  /// Verifies every single row of the audit trail hash chain and HMACs.
  Future<({bool valid, int count, int? brokenId, String? reason})>
  verifyAuditChain(ServerVault vault) async {
    final rows = await (select(
      auditEntries,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    var expectedPrev = '0' * 64;
    for (final row in rows) {
      if (row.prevHash != expectedPrev) {
        return (
          valid: false,
          count: rows.length,
          brokenId: row.id,
          reason: 'prev_hash mismatch at audit id=${row.id}',
        );
      }
      final payload =
          '${row.prevHash}|${row.at}|${row.actor}|${row.event}|${row.detail}';
      final expectedHash = await EvmCrypto.sha256Hex(utf8.encode(payload));
      if (row.entryHash != expectedHash) {
        return (
          valid: false,
          count: rows.length,
          brokenId: row.id,
          reason: 'entry_hash tampered at audit id=${row.id}',
        );
      }
      final macOk = await vault.verifyAuditHash(row.entryHash, row.entryMac);
      if (!macOk) {
        return (
          valid: false,
          count: rows.length,
          brokenId: row.id,
          reason: 'HMAC verification failed at audit id=${row.id}',
        );
      }
      expectedPrev = row.entryHash;
    }
    return (valid: true, count: rows.length, brokenId: null, reason: null);
  }

  /// Closes both the Drift wrapper and the underlying SQLite connection pool.
  Future<void> closeAll() async {
    await close();
    await rawSqlite.close();
  }
}
