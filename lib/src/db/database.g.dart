// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $StationsTable extends Stations with TableInfo<$StationsTable, Station> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyEncMeta = const VerificationMeta('keyEnc');
  @override
  late final GeneratedColumn<Uint8List> keyEnc = GeneratedColumn<Uint8List>(
    'key_enc',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadedAtMeta = const VerificationMeta(
    'loadedAt',
  );
  @override
  late final GeneratedColumn<String> loadedAt = GeneratedColumn<String>(
    'loaded_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reuseDelayMinutesMeta = const VerificationMeta(
    'reuseDelayMinutes',
  );
  @override
  late final GeneratedColumn<int> reuseDelayMinutes = GeneratedColumn<int>(
    'reuse_delay_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _lockedAtMeta = const VerificationMeta(
    'lockedAt',
  );
  @override
  late final GeneratedColumn<String> lockedAt = GeneratedColumn<String>(
    'locked_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unlockAtMeta = const VerificationMeta(
    'unlockAt',
  );
  @override
  late final GeneratedColumn<String> unlockAt = GeneratedColumn<String>(
    'unlock_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cycleNoMeta = const VerificationMeta(
    'cycleNo',
  );
  @override
  late final GeneratedColumn<int> cycleNo = GeneratedColumn<int>(
    'cycle_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _manualLockMeta = const VerificationMeta(
    'manualLock',
  );
  @override
  late final GeneratedColumn<bool> manualLock = GeneratedColumn<bool>(
    'manual_lock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("manual_lock" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    stationId,
    name,
    keyEnc,
    status,
    createdAt,
    loadedAt,
    reuseDelayMinutes,
    lockedAt,
    unlockAt,
    cycleNo,
    manualLock,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Station> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('key_enc')) {
      context.handle(
        _keyEncMeta,
        keyEnc.isAcceptableOrUnknown(data['key_enc']!, _keyEncMeta),
      );
    } else if (isInserting) {
      context.missing(_keyEncMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('loaded_at')) {
      context.handle(
        _loadedAtMeta,
        loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta),
      );
    }
    if (data.containsKey('reuse_delay_minutes')) {
      context.handle(
        _reuseDelayMinutesMeta,
        reuseDelayMinutes.isAcceptableOrUnknown(
          data['reuse_delay_minutes']!,
          _reuseDelayMinutesMeta,
        ),
      );
    }
    if (data.containsKey('locked_at')) {
      context.handle(
        _lockedAtMeta,
        lockedAt.isAcceptableOrUnknown(data['locked_at']!, _lockedAtMeta),
      );
    }
    if (data.containsKey('unlock_at')) {
      context.handle(
        _unlockAtMeta,
        unlockAt.isAcceptableOrUnknown(data['unlock_at']!, _unlockAtMeta),
      );
    }
    if (data.containsKey('cycle_no')) {
      context.handle(
        _cycleNoMeta,
        cycleNo.isAcceptableOrUnknown(data['cycle_no']!, _cycleNoMeta),
      );
    }
    if (data.containsKey('manual_lock')) {
      context.handle(
        _manualLockMeta,
        manualLock.isAcceptableOrUnknown(data['manual_lock']!, _manualLockMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId};
  @override
  Station map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Station(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      keyEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}key_enc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      loadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loaded_at'],
      ),
      reuseDelayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reuse_delay_minutes'],
      )!,
      lockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locked_at'],
      ),
      unlockAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unlock_at'],
      ),
      cycleNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_no'],
      )!,
      manualLock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}manual_lock'],
      )!,
    );
  }

  @override
  $StationsTable createAlias(String alias) {
    return $StationsTable(attachedDatabase, alias);
  }
}

class Station extends DataClass implements Insertable<Station> {
  /// Short unique station identifier (e.g. `ST01`).
  final String stationId;

  /// Human-readable station display name.
  final String name;

  /// AES-256-GCM sealed 32-byte station signing key for the active cycle.
  final Uint8List keyEnc;

  /// Lifecycle status (`draft`, `loaded`, or `result_received`).
  final String status;

  /// UTC ISO-8601 creation timestamp.
  final String createdAt;

  /// UTC ISO-8601 timestamp when the station was last loaded to a device.
  final String? loadedAt;

  /// Minimum waiting period in minutes before unlocking a completed station.
  final int reuseDelayMinutes;

  /// UTC ISO-8601 timestamp when locked after a verified result.
  final String? lockedAt;

  /// UTC ISO-8601 timestamp after which the station may be unlocked.
  final String? unlockAt;

  /// Monotonically increasing election cycle number for this station.
  final int cycleNo;

  /// Whether an administrator manually locked this station from editing.
  final bool manualLock;
  const Station({
    required this.stationId,
    required this.name,
    required this.keyEnc,
    required this.status,
    required this.createdAt,
    this.loadedAt,
    required this.reuseDelayMinutes,
    this.lockedAt,
    this.unlockAt,
    required this.cycleNo,
    required this.manualLock,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['name'] = Variable<String>(name);
    map['key_enc'] = Variable<Uint8List>(keyEnc);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || loadedAt != null) {
      map['loaded_at'] = Variable<String>(loadedAt);
    }
    map['reuse_delay_minutes'] = Variable<int>(reuseDelayMinutes);
    if (!nullToAbsent || lockedAt != null) {
      map['locked_at'] = Variable<String>(lockedAt);
    }
    if (!nullToAbsent || unlockAt != null) {
      map['unlock_at'] = Variable<String>(unlockAt);
    }
    map['cycle_no'] = Variable<int>(cycleNo);
    map['manual_lock'] = Variable<bool>(manualLock);
    return map;
  }

  StationsCompanion toCompanion(bool nullToAbsent) {
    return StationsCompanion(
      stationId: Value(stationId),
      name: Value(name),
      keyEnc: Value(keyEnc),
      status: Value(status),
      createdAt: Value(createdAt),
      loadedAt: loadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(loadedAt),
      reuseDelayMinutes: Value(reuseDelayMinutes),
      lockedAt: lockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedAt),
      unlockAt: unlockAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockAt),
      cycleNo: Value(cycleNo),
      manualLock: Value(manualLock),
    );
  }

  factory Station.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Station(
      stationId: serializer.fromJson<String>(json['stationId']),
      name: serializer.fromJson<String>(json['name']),
      keyEnc: serializer.fromJson<Uint8List>(json['keyEnc']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      loadedAt: serializer.fromJson<String?>(json['loadedAt']),
      reuseDelayMinutes: serializer.fromJson<int>(json['reuseDelayMinutes']),
      lockedAt: serializer.fromJson<String?>(json['lockedAt']),
      unlockAt: serializer.fromJson<String?>(json['unlockAt']),
      cycleNo: serializer.fromJson<int>(json['cycleNo']),
      manualLock: serializer.fromJson<bool>(json['manualLock']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'name': serializer.toJson<String>(name),
      'keyEnc': serializer.toJson<Uint8List>(keyEnc),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<String>(createdAt),
      'loadedAt': serializer.toJson<String?>(loadedAt),
      'reuseDelayMinutes': serializer.toJson<int>(reuseDelayMinutes),
      'lockedAt': serializer.toJson<String?>(lockedAt),
      'unlockAt': serializer.toJson<String?>(unlockAt),
      'cycleNo': serializer.toJson<int>(cycleNo),
      'manualLock': serializer.toJson<bool>(manualLock),
    };
  }

  Station copyWith({
    String? stationId,
    String? name,
    Uint8List? keyEnc,
    String? status,
    String? createdAt,
    Value<String?> loadedAt = const Value.absent(),
    int? reuseDelayMinutes,
    Value<String?> lockedAt = const Value.absent(),
    Value<String?> unlockAt = const Value.absent(),
    int? cycleNo,
    bool? manualLock,
  }) => Station(
    stationId: stationId ?? this.stationId,
    name: name ?? this.name,
    keyEnc: keyEnc ?? this.keyEnc,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    loadedAt: loadedAt.present ? loadedAt.value : this.loadedAt,
    reuseDelayMinutes: reuseDelayMinutes ?? this.reuseDelayMinutes,
    lockedAt: lockedAt.present ? lockedAt.value : this.lockedAt,
    unlockAt: unlockAt.present ? unlockAt.value : this.unlockAt,
    cycleNo: cycleNo ?? this.cycleNo,
    manualLock: manualLock ?? this.manualLock,
  );
  Station copyWithCompanion(StationsCompanion data) {
    return Station(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      name: data.name.present ? data.name.value : this.name,
      keyEnc: data.keyEnc.present ? data.keyEnc.value : this.keyEnc,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
      reuseDelayMinutes: data.reuseDelayMinutes.present
          ? data.reuseDelayMinutes.value
          : this.reuseDelayMinutes,
      lockedAt: data.lockedAt.present ? data.lockedAt.value : this.lockedAt,
      unlockAt: data.unlockAt.present ? data.unlockAt.value : this.unlockAt,
      cycleNo: data.cycleNo.present ? data.cycleNo.value : this.cycleNo,
      manualLock: data.manualLock.present
          ? data.manualLock.value
          : this.manualLock,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Station(')
          ..write('stationId: $stationId, ')
          ..write('name: $name, ')
          ..write('keyEnc: $keyEnc, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('reuseDelayMinutes: $reuseDelayMinutes, ')
          ..write('lockedAt: $lockedAt, ')
          ..write('unlockAt: $unlockAt, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('manualLock: $manualLock')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stationId,
    name,
    $driftBlobEquality.hash(keyEnc),
    status,
    createdAt,
    loadedAt,
    reuseDelayMinutes,
    lockedAt,
    unlockAt,
    cycleNo,
    manualLock,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Station &&
          other.stationId == this.stationId &&
          other.name == this.name &&
          $driftBlobEquality.equals(other.keyEnc, this.keyEnc) &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.loadedAt == this.loadedAt &&
          other.reuseDelayMinutes == this.reuseDelayMinutes &&
          other.lockedAt == this.lockedAt &&
          other.unlockAt == this.unlockAt &&
          other.cycleNo == this.cycleNo &&
          other.manualLock == this.manualLock);
}

class StationsCompanion extends UpdateCompanion<Station> {
  final Value<String> stationId;
  final Value<String> name;
  final Value<Uint8List> keyEnc;
  final Value<String> status;
  final Value<String> createdAt;
  final Value<String?> loadedAt;
  final Value<int> reuseDelayMinutes;
  final Value<String?> lockedAt;
  final Value<String?> unlockAt;
  final Value<int> cycleNo;
  final Value<bool> manualLock;
  final Value<int> rowid;
  const StationsCompanion({
    this.stationId = const Value.absent(),
    this.name = const Value.absent(),
    this.keyEnc = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.loadedAt = const Value.absent(),
    this.reuseDelayMinutes = const Value.absent(),
    this.lockedAt = const Value.absent(),
    this.unlockAt = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.manualLock = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StationsCompanion.insert({
    required String stationId,
    required String name,
    required Uint8List keyEnc,
    this.status = const Value.absent(),
    required String createdAt,
    this.loadedAt = const Value.absent(),
    this.reuseDelayMinutes = const Value.absent(),
    this.lockedAt = const Value.absent(),
    this.unlockAt = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.manualLock = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       name = Value(name),
       keyEnc = Value(keyEnc),
       createdAt = Value(createdAt);
  static Insertable<Station> custom({
    Expression<String>? stationId,
    Expression<String>? name,
    Expression<Uint8List>? keyEnc,
    Expression<String>? status,
    Expression<String>? createdAt,
    Expression<String>? loadedAt,
    Expression<int>? reuseDelayMinutes,
    Expression<String>? lockedAt,
    Expression<String>? unlockAt,
    Expression<int>? cycleNo,
    Expression<bool>? manualLock,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (name != null) 'name': name,
      if (keyEnc != null) 'key_enc': keyEnc,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (loadedAt != null) 'loaded_at': loadedAt,
      if (reuseDelayMinutes != null) 'reuse_delay_minutes': reuseDelayMinutes,
      if (lockedAt != null) 'locked_at': lockedAt,
      if (unlockAt != null) 'unlock_at': unlockAt,
      if (cycleNo != null) 'cycle_no': cycleNo,
      if (manualLock != null) 'manual_lock': manualLock,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StationsCompanion copyWith({
    Value<String>? stationId,
    Value<String>? name,
    Value<Uint8List>? keyEnc,
    Value<String>? status,
    Value<String>? createdAt,
    Value<String?>? loadedAt,
    Value<int>? reuseDelayMinutes,
    Value<String?>? lockedAt,
    Value<String?>? unlockAt,
    Value<int>? cycleNo,
    Value<bool>? manualLock,
    Value<int>? rowid,
  }) {
    return StationsCompanion(
      stationId: stationId ?? this.stationId,
      name: name ?? this.name,
      keyEnc: keyEnc ?? this.keyEnc,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      loadedAt: loadedAt ?? this.loadedAt,
      reuseDelayMinutes: reuseDelayMinutes ?? this.reuseDelayMinutes,
      lockedAt: lockedAt ?? this.lockedAt,
      unlockAt: unlockAt ?? this.unlockAt,
      cycleNo: cycleNo ?? this.cycleNo,
      manualLock: manualLock ?? this.manualLock,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (keyEnc.present) {
      map['key_enc'] = Variable<Uint8List>(keyEnc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<String>(loadedAt.value);
    }
    if (reuseDelayMinutes.present) {
      map['reuse_delay_minutes'] = Variable<int>(reuseDelayMinutes.value);
    }
    if (lockedAt.present) {
      map['locked_at'] = Variable<String>(lockedAt.value);
    }
    if (unlockAt.present) {
      map['unlock_at'] = Variable<String>(unlockAt.value);
    }
    if (cycleNo.present) {
      map['cycle_no'] = Variable<int>(cycleNo.value);
    }
    if (manualLock.present) {
      map['manual_lock'] = Variable<bool>(manualLock.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StationsCompanion(')
          ..write('stationId: $stationId, ')
          ..write('name: $name, ')
          ..write('keyEnc: $keyEnc, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('reuseDelayMinutes: $reuseDelayMinutes, ')
          ..write('lockedAt: $lockedAt, ')
          ..write('unlockAt: $unlockAt, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('manualLock: $manualLock, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CandidatesTable extends Candidates
    with TableInfo<$CandidatesTable, Candidate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [stationId, position, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'candidates';
  @override
  VerificationContext validateIntegrity(
    Insertable<Candidate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId, position};
  @override
  Candidate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Candidate(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $CandidatesTable createAlias(String alias) {
    return $CandidatesTable(attachedDatabase, alias);
  }
}

class Candidate extends DataClass implements Insertable<Candidate> {
  /// Foreign station identifier.
  final String stationId;

  /// 1-based button position (`1`..`3`).
  final int position;

  /// Candidate display name (1–19 printable ASCII chars, no `|`).
  final String name;
  const Candidate({
    required this.stationId,
    required this.position,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    return map;
  }

  CandidatesCompanion toCompanion(bool nullToAbsent) {
    return CandidatesCompanion(
      stationId: Value(stationId),
      position: Value(position),
      name: Value(name),
    );
  }

  factory Candidate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Candidate(
      stationId: serializer.fromJson<String>(json['stationId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
    };
  }

  Candidate copyWith({String? stationId, int? position, String? name}) =>
      Candidate(
        stationId: stationId ?? this.stationId,
        position: position ?? this.position,
        name: name ?? this.name,
      );
  Candidate copyWithCompanion(CandidatesCompanion data) {
    return Candidate(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Candidate(')
          ..write('stationId: $stationId, ')
          ..write('position: $position, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stationId, position, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Candidate &&
          other.stationId == this.stationId &&
          other.position == this.position &&
          other.name == this.name);
}

class CandidatesCompanion extends UpdateCompanion<Candidate> {
  final Value<String> stationId;
  final Value<int> position;
  final Value<String> name;
  final Value<int> rowid;
  const CandidatesCompanion({
    this.stationId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CandidatesCompanion.insert({
    required String stationId,
    required int position,
    required String name,
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       position = Value(position),
       name = Value(name);
  static Insertable<Candidate> custom({
    Expression<String>? stationId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CandidatesCompanion copyWith({
    Value<String>? stationId,
    Value<int>? position,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return CandidatesCompanion(
      stationId: stationId ?? this.stationId,
      position: position ?? this.position,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CandidatesCompanion(')
          ..write('stationId: $stationId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VotersTable extends Voters with TableInfo<$VotersTable, Voter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VotersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voterIdMeta = const VerificationMeta(
    'voterId',
  );
  @override
  late final GeneratedColumn<String> voterId = GeneratedColumn<String>(
    'voter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _dobMeta = const VerificationMeta('dob');
  @override
  late final GeneratedColumn<String> dob = GeneratedColumn<String>(
    'dob',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateEncMeta = const VerificationMeta(
    'templateEnc',
  );
  @override
  late final GeneratedColumn<Uint8List> templateEnc =
      GeneratedColumn<Uint8List>(
        'template_enc',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _enrolledAtMeta = const VerificationMeta(
    'enrolledAt',
  );
  @override
  late final GeneratedColumn<String> enrolledAt = GeneratedColumn<String>(
    'enrolled_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    stationId,
    ref,
    name,
    voterId,
    dob,
    gender,
    templateEnc,
    enrolledAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Voter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('voter_id')) {
      context.handle(
        _voterIdMeta,
        voterId.isAcceptableOrUnknown(data['voter_id']!, _voterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_voterIdMeta);
    }
    if (data.containsKey('dob')) {
      context.handle(
        _dobMeta,
        dob.isAcceptableOrUnknown(data['dob']!, _dobMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('template_enc')) {
      context.handle(
        _templateEncMeta,
        templateEnc.isAcceptableOrUnknown(
          data['template_enc']!,
          _templateEncMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateEncMeta);
    }
    if (data.containsKey('enrolled_at')) {
      context.handle(
        _enrolledAtMeta,
        enrolledAt.isAcceptableOrUnknown(data['enrolled_at']!, _enrolledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_enrolledAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId, ref};
  @override
  Voter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Voter(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      voterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voter_id'],
      )!,
      dob: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dob'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      templateEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}template_enc'],
      )!,
      enrolledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enrolled_at'],
      )!,
    );
  }

  @override
  $VotersTable createAlias(String alias) {
    return $VotersTable(attachedDatabase, alias);
  }
}

class Voter extends DataClass implements Insertable<Voter> {
  /// Assigned polling station identifier.
  final String stationId;

  /// Station-local voter reference (`V001`..`V064`).
  final String ref;

  /// Voter full name.
  final String name;

  /// Globally unique external voter ID (e.g. EPIC number).
  final String voterId;

  /// Optional date of birth string.
  final String? dob;

  /// Optional gender string.
  final String? gender;

  /// AES-256-GCM sealed 768-byte R307 fingerprint template.
  final Uint8List templateEnc;

  /// UTC ISO-8601 enrollment timestamp.
  final String enrolledAt;
  const Voter({
    required this.stationId,
    required this.ref,
    required this.name,
    required this.voterId,
    this.dob,
    this.gender,
    required this.templateEnc,
    required this.enrolledAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['ref'] = Variable<String>(ref);
    map['name'] = Variable<String>(name);
    map['voter_id'] = Variable<String>(voterId);
    if (!nullToAbsent || dob != null) {
      map['dob'] = Variable<String>(dob);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    map['template_enc'] = Variable<Uint8List>(templateEnc);
    map['enrolled_at'] = Variable<String>(enrolledAt);
    return map;
  }

  VotersCompanion toCompanion(bool nullToAbsent) {
    return VotersCompanion(
      stationId: Value(stationId),
      ref: Value(ref),
      name: Value(name),
      voterId: Value(voterId),
      dob: dob == null && nullToAbsent ? const Value.absent() : Value(dob),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      templateEnc: Value(templateEnc),
      enrolledAt: Value(enrolledAt),
    );
  }

  factory Voter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Voter(
      stationId: serializer.fromJson<String>(json['stationId']),
      ref: serializer.fromJson<String>(json['ref']),
      name: serializer.fromJson<String>(json['name']),
      voterId: serializer.fromJson<String>(json['voterId']),
      dob: serializer.fromJson<String?>(json['dob']),
      gender: serializer.fromJson<String?>(json['gender']),
      templateEnc: serializer.fromJson<Uint8List>(json['templateEnc']),
      enrolledAt: serializer.fromJson<String>(json['enrolledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'ref': serializer.toJson<String>(ref),
      'name': serializer.toJson<String>(name),
      'voterId': serializer.toJson<String>(voterId),
      'dob': serializer.toJson<String?>(dob),
      'gender': serializer.toJson<String?>(gender),
      'templateEnc': serializer.toJson<Uint8List>(templateEnc),
      'enrolledAt': serializer.toJson<String>(enrolledAt),
    };
  }

  Voter copyWith({
    String? stationId,
    String? ref,
    String? name,
    String? voterId,
    Value<String?> dob = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Uint8List? templateEnc,
    String? enrolledAt,
  }) => Voter(
    stationId: stationId ?? this.stationId,
    ref: ref ?? this.ref,
    name: name ?? this.name,
    voterId: voterId ?? this.voterId,
    dob: dob.present ? dob.value : this.dob,
    gender: gender.present ? gender.value : this.gender,
    templateEnc: templateEnc ?? this.templateEnc,
    enrolledAt: enrolledAt ?? this.enrolledAt,
  );
  Voter copyWithCompanion(VotersCompanion data) {
    return Voter(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      ref: data.ref.present ? data.ref.value : this.ref,
      name: data.name.present ? data.name.value : this.name,
      voterId: data.voterId.present ? data.voterId.value : this.voterId,
      dob: data.dob.present ? data.dob.value : this.dob,
      gender: data.gender.present ? data.gender.value : this.gender,
      templateEnc: data.templateEnc.present
          ? data.templateEnc.value
          : this.templateEnc,
      enrolledAt: data.enrolledAt.present
          ? data.enrolledAt.value
          : this.enrolledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Voter(')
          ..write('stationId: $stationId, ')
          ..write('ref: $ref, ')
          ..write('name: $name, ')
          ..write('voterId: $voterId, ')
          ..write('dob: $dob, ')
          ..write('gender: $gender, ')
          ..write('templateEnc: $templateEnc, ')
          ..write('enrolledAt: $enrolledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stationId,
    ref,
    name,
    voterId,
    dob,
    gender,
    $driftBlobEquality.hash(templateEnc),
    enrolledAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Voter &&
          other.stationId == this.stationId &&
          other.ref == this.ref &&
          other.name == this.name &&
          other.voterId == this.voterId &&
          other.dob == this.dob &&
          other.gender == this.gender &&
          $driftBlobEquality.equals(other.templateEnc, this.templateEnc) &&
          other.enrolledAt == this.enrolledAt);
}

class VotersCompanion extends UpdateCompanion<Voter> {
  final Value<String> stationId;
  final Value<String> ref;
  final Value<String> name;
  final Value<String> voterId;
  final Value<String?> dob;
  final Value<String?> gender;
  final Value<Uint8List> templateEnc;
  final Value<String> enrolledAt;
  final Value<int> rowid;
  const VotersCompanion({
    this.stationId = const Value.absent(),
    this.ref = const Value.absent(),
    this.name = const Value.absent(),
    this.voterId = const Value.absent(),
    this.dob = const Value.absent(),
    this.gender = const Value.absent(),
    this.templateEnc = const Value.absent(),
    this.enrolledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VotersCompanion.insert({
    required String stationId,
    required String ref,
    required String name,
    required String voterId,
    this.dob = const Value.absent(),
    this.gender = const Value.absent(),
    required Uint8List templateEnc,
    required String enrolledAt,
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       ref = Value(ref),
       name = Value(name),
       voterId = Value(voterId),
       templateEnc = Value(templateEnc),
       enrolledAt = Value(enrolledAt);
  static Insertable<Voter> custom({
    Expression<String>? stationId,
    Expression<String>? ref,
    Expression<String>? name,
    Expression<String>? voterId,
    Expression<String>? dob,
    Expression<String>? gender,
    Expression<Uint8List>? templateEnc,
    Expression<String>? enrolledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (ref != null) 'ref': ref,
      if (name != null) 'name': name,
      if (voterId != null) 'voter_id': voterId,
      if (dob != null) 'dob': dob,
      if (gender != null) 'gender': gender,
      if (templateEnc != null) 'template_enc': templateEnc,
      if (enrolledAt != null) 'enrolled_at': enrolledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VotersCompanion copyWith({
    Value<String>? stationId,
    Value<String>? ref,
    Value<String>? name,
    Value<String>? voterId,
    Value<String?>? dob,
    Value<String?>? gender,
    Value<Uint8List>? templateEnc,
    Value<String>? enrolledAt,
    Value<int>? rowid,
  }) {
    return VotersCompanion(
      stationId: stationId ?? this.stationId,
      ref: ref ?? this.ref,
      name: name ?? this.name,
      voterId: voterId ?? this.voterId,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      templateEnc: templateEnc ?? this.templateEnc,
      enrolledAt: enrolledAt ?? this.enrolledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (voterId.present) {
      map['voter_id'] = Variable<String>(voterId.value);
    }
    if (dob.present) {
      map['dob'] = Variable<String>(dob.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (templateEnc.present) {
      map['template_enc'] = Variable<Uint8List>(templateEnc.value);
    }
    if (enrolledAt.present) {
      map['enrolled_at'] = Variable<String>(enrolledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VotersCompanion(')
          ..write('stationId: $stationId, ')
          ..write('ref: $ref, ')
          ..write('name: $name, ')
          ..write('voterId: $voterId, ')
          ..write('dob: $dob, ')
          ..write('gender: $gender, ')
          ..write('templateEnc: $templateEnc, ')
          ..write('enrolledAt: $enrolledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResultsTable extends Results with TableInfo<$ResultsTable, Result> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<String> receivedAt = GeneratedColumn<String>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _macMeta = const VerificationMeta('mac');
  @override
  late final GeneratedColumn<String> mac = GeneratedColumn<String>(
    'mac',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
  );
  static const VerificationMeta _issuesMeta = const VerificationMeta('issues');
  @override
  late final GeneratedColumn<String> issues = GeneratedColumn<String>(
    'issues',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _talliesMeta = const VerificationMeta(
    'tallies',
  );
  @override
  late final GeneratedColumn<String> tallies = GeneratedColumn<String>(
    'tallies',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _votedMeta = const VerificationMeta('voted');
  @override
  late final GeneratedColumn<int> voted = GeneratedColumn<int>(
    'voted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refsMeta = const VerificationMeta('refs');
  @override
  late final GeneratedColumn<String> refs = GeneratedColumn<String>(
    'refs',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleNoMeta = const VerificationMeta(
    'cycleNo',
  );
  @override
  late final GeneratedColumn<int> cycleNo = GeneratedColumn<int>(
    'cycle_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _registeredCountMeta = const VerificationMeta(
    'registeredCount',
  );
  @override
  late final GeneratedColumn<int> registeredCount = GeneratedColumn<int>(
    'registered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _candidateNamesMeta = const VerificationMeta(
    'candidateNames',
  );
  @override
  late final GeneratedColumn<String> candidateNames = GeneratedColumn<String>(
    'candidate_names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    stationId,
    receivedAt,
    body,
    mac,
    verified,
    issues,
    tallies,
    voted,
    refs,
    cycleNo,
    registeredCount,
    candidateNames,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'results';
  @override
  VerificationContext validateIntegrity(
    Insertable<Result> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('mac')) {
      context.handle(
        _macMeta,
        mac.isAcceptableOrUnknown(data['mac']!, _macMeta),
      );
    } else if (isInserting) {
      context.missing(_macMeta);
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_verifiedMeta);
    }
    if (data.containsKey('issues')) {
      context.handle(
        _issuesMeta,
        issues.isAcceptableOrUnknown(data['issues']!, _issuesMeta),
      );
    } else if (isInserting) {
      context.missing(_issuesMeta);
    }
    if (data.containsKey('tallies')) {
      context.handle(
        _talliesMeta,
        tallies.isAcceptableOrUnknown(data['tallies']!, _talliesMeta),
      );
    } else if (isInserting) {
      context.missing(_talliesMeta);
    }
    if (data.containsKey('voted')) {
      context.handle(
        _votedMeta,
        voted.isAcceptableOrUnknown(data['voted']!, _votedMeta),
      );
    } else if (isInserting) {
      context.missing(_votedMeta);
    }
    if (data.containsKey('refs')) {
      context.handle(
        _refsMeta,
        refs.isAcceptableOrUnknown(data['refs']!, _refsMeta),
      );
    } else if (isInserting) {
      context.missing(_refsMeta);
    }
    if (data.containsKey('cycle_no')) {
      context.handle(
        _cycleNoMeta,
        cycleNo.isAcceptableOrUnknown(data['cycle_no']!, _cycleNoMeta),
      );
    }
    if (data.containsKey('registered_count')) {
      context.handle(
        _registeredCountMeta,
        registeredCount.isAcceptableOrUnknown(
          data['registered_count']!,
          _registeredCountMeta,
        ),
      );
    }
    if (data.containsKey('candidate_names')) {
      context.handle(
        _candidateNamesMeta,
        candidateNames.isAcceptableOrUnknown(
          data['candidate_names']!,
          _candidateNamesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Result map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Result(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}received_at'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      mac: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mac'],
      )!,
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      issues: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issues'],
      )!,
      tallies: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tallies'],
      )!,
      voted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}voted'],
      )!,
      refs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refs'],
      )!,
      cycleNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_no'],
      )!,
      registeredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}registered_count'],
      )!,
      candidateNames: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}candidate_names'],
      )!,
    );
  }

  @override
  $ResultsTable createAlias(String alias) {
    return $ResultsTable(attachedDatabase, alias);
  }
}

class Result extends DataClass implements Insertable<Result> {
  /// Auto-incrementing result row ID.
  final int id;

  /// Station identifier that produced this result.
  final String stationId;

  /// UTC ISO-8601 timestamp when the result was received.
  final String receivedAt;

  /// Raw semicolon-delimited result payload string.
  final String body;

  /// Hex-encoded HMAC-SHA256 tag over [body].
  final String mac;

  /// Whether HMAC verification and all roster/arithmetic checks passed.
  final bool verified;

  /// JSON-encoded list of verification failure descriptions.
  final String issues;

  /// JSON-encoded list of per-candidate vote counts.
  final String tallies;

  /// Total votes cast in this result.
  final int voted;

  /// JSON-encoded list of voter references who voted.
  final String refs;

  /// Election cycle number this result belongs to.
  final int cycleNo;

  /// Total registered voters at the time the result was recorded.
  final int registeredCount;

  /// JSON-encoded snapshot of candidate names at result collection time.
  final String candidateNames;
  const Result({
    required this.id,
    required this.stationId,
    required this.receivedAt,
    required this.body,
    required this.mac,
    required this.verified,
    required this.issues,
    required this.tallies,
    required this.voted,
    required this.refs,
    required this.cycleNo,
    required this.registeredCount,
    required this.candidateNames,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['station_id'] = Variable<String>(stationId);
    map['received_at'] = Variable<String>(receivedAt);
    map['body'] = Variable<String>(body);
    map['mac'] = Variable<String>(mac);
    map['verified'] = Variable<bool>(verified);
    map['issues'] = Variable<String>(issues);
    map['tallies'] = Variable<String>(tallies);
    map['voted'] = Variable<int>(voted);
    map['refs'] = Variable<String>(refs);
    map['cycle_no'] = Variable<int>(cycleNo);
    map['registered_count'] = Variable<int>(registeredCount);
    map['candidate_names'] = Variable<String>(candidateNames);
    return map;
  }

  ResultsCompanion toCompanion(bool nullToAbsent) {
    return ResultsCompanion(
      id: Value(id),
      stationId: Value(stationId),
      receivedAt: Value(receivedAt),
      body: Value(body),
      mac: Value(mac),
      verified: Value(verified),
      issues: Value(issues),
      tallies: Value(tallies),
      voted: Value(voted),
      refs: Value(refs),
      cycleNo: Value(cycleNo),
      registeredCount: Value(registeredCount),
      candidateNames: Value(candidateNames),
    );
  }

  factory Result.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Result(
      id: serializer.fromJson<int>(json['id']),
      stationId: serializer.fromJson<String>(json['stationId']),
      receivedAt: serializer.fromJson<String>(json['receivedAt']),
      body: serializer.fromJson<String>(json['body']),
      mac: serializer.fromJson<String>(json['mac']),
      verified: serializer.fromJson<bool>(json['verified']),
      issues: serializer.fromJson<String>(json['issues']),
      tallies: serializer.fromJson<String>(json['tallies']),
      voted: serializer.fromJson<int>(json['voted']),
      refs: serializer.fromJson<String>(json['refs']),
      cycleNo: serializer.fromJson<int>(json['cycleNo']),
      registeredCount: serializer.fromJson<int>(json['registeredCount']),
      candidateNames: serializer.fromJson<String>(json['candidateNames']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'stationId': serializer.toJson<String>(stationId),
      'receivedAt': serializer.toJson<String>(receivedAt),
      'body': serializer.toJson<String>(body),
      'mac': serializer.toJson<String>(mac),
      'verified': serializer.toJson<bool>(verified),
      'issues': serializer.toJson<String>(issues),
      'tallies': serializer.toJson<String>(tallies),
      'voted': serializer.toJson<int>(voted),
      'refs': serializer.toJson<String>(refs),
      'cycleNo': serializer.toJson<int>(cycleNo),
      'registeredCount': serializer.toJson<int>(registeredCount),
      'candidateNames': serializer.toJson<String>(candidateNames),
    };
  }

  Result copyWith({
    int? id,
    String? stationId,
    String? receivedAt,
    String? body,
    String? mac,
    bool? verified,
    String? issues,
    String? tallies,
    int? voted,
    String? refs,
    int? cycleNo,
    int? registeredCount,
    String? candidateNames,
  }) => Result(
    id: id ?? this.id,
    stationId: stationId ?? this.stationId,
    receivedAt: receivedAt ?? this.receivedAt,
    body: body ?? this.body,
    mac: mac ?? this.mac,
    verified: verified ?? this.verified,
    issues: issues ?? this.issues,
    tallies: tallies ?? this.tallies,
    voted: voted ?? this.voted,
    refs: refs ?? this.refs,
    cycleNo: cycleNo ?? this.cycleNo,
    registeredCount: registeredCount ?? this.registeredCount,
    candidateNames: candidateNames ?? this.candidateNames,
  );
  Result copyWithCompanion(ResultsCompanion data) {
    return Result(
      id: data.id.present ? data.id.value : this.id,
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      body: data.body.present ? data.body.value : this.body,
      mac: data.mac.present ? data.mac.value : this.mac,
      verified: data.verified.present ? data.verified.value : this.verified,
      issues: data.issues.present ? data.issues.value : this.issues,
      tallies: data.tallies.present ? data.tallies.value : this.tallies,
      voted: data.voted.present ? data.voted.value : this.voted,
      refs: data.refs.present ? data.refs.value : this.refs,
      cycleNo: data.cycleNo.present ? data.cycleNo.value : this.cycleNo,
      registeredCount: data.registeredCount.present
          ? data.registeredCount.value
          : this.registeredCount,
      candidateNames: data.candidateNames.present
          ? data.candidateNames.value
          : this.candidateNames,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Result(')
          ..write('id: $id, ')
          ..write('stationId: $stationId, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('body: $body, ')
          ..write('mac: $mac, ')
          ..write('verified: $verified, ')
          ..write('issues: $issues, ')
          ..write('tallies: $tallies, ')
          ..write('voted: $voted, ')
          ..write('refs: $refs, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('registeredCount: $registeredCount, ')
          ..write('candidateNames: $candidateNames')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    stationId,
    receivedAt,
    body,
    mac,
    verified,
    issues,
    tallies,
    voted,
    refs,
    cycleNo,
    registeredCount,
    candidateNames,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Result &&
          other.id == this.id &&
          other.stationId == this.stationId &&
          other.receivedAt == this.receivedAt &&
          other.body == this.body &&
          other.mac == this.mac &&
          other.verified == this.verified &&
          other.issues == this.issues &&
          other.tallies == this.tallies &&
          other.voted == this.voted &&
          other.refs == this.refs &&
          other.cycleNo == this.cycleNo &&
          other.registeredCount == this.registeredCount &&
          other.candidateNames == this.candidateNames);
}

class ResultsCompanion extends UpdateCompanion<Result> {
  final Value<int> id;
  final Value<String> stationId;
  final Value<String> receivedAt;
  final Value<String> body;
  final Value<String> mac;
  final Value<bool> verified;
  final Value<String> issues;
  final Value<String> tallies;
  final Value<int> voted;
  final Value<String> refs;
  final Value<int> cycleNo;
  final Value<int> registeredCount;
  final Value<String> candidateNames;
  const ResultsCompanion({
    this.id = const Value.absent(),
    this.stationId = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.body = const Value.absent(),
    this.mac = const Value.absent(),
    this.verified = const Value.absent(),
    this.issues = const Value.absent(),
    this.tallies = const Value.absent(),
    this.voted = const Value.absent(),
    this.refs = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.registeredCount = const Value.absent(),
    this.candidateNames = const Value.absent(),
  });
  ResultsCompanion.insert({
    this.id = const Value.absent(),
    required String stationId,
    required String receivedAt,
    required String body,
    required String mac,
    required bool verified,
    required String issues,
    required String tallies,
    required int voted,
    required String refs,
    this.cycleNo = const Value.absent(),
    this.registeredCount = const Value.absent(),
    this.candidateNames = const Value.absent(),
  }) : stationId = Value(stationId),
       receivedAt = Value(receivedAt),
       body = Value(body),
       mac = Value(mac),
       verified = Value(verified),
       issues = Value(issues),
       tallies = Value(tallies),
       voted = Value(voted),
       refs = Value(refs);
  static Insertable<Result> custom({
    Expression<int>? id,
    Expression<String>? stationId,
    Expression<String>? receivedAt,
    Expression<String>? body,
    Expression<String>? mac,
    Expression<bool>? verified,
    Expression<String>? issues,
    Expression<String>? tallies,
    Expression<int>? voted,
    Expression<String>? refs,
    Expression<int>? cycleNo,
    Expression<int>? registeredCount,
    Expression<String>? candidateNames,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stationId != null) 'station_id': stationId,
      if (receivedAt != null) 'received_at': receivedAt,
      if (body != null) 'body': body,
      if (mac != null) 'mac': mac,
      if (verified != null) 'verified': verified,
      if (issues != null) 'issues': issues,
      if (tallies != null) 'tallies': tallies,
      if (voted != null) 'voted': voted,
      if (refs != null) 'refs': refs,
      if (cycleNo != null) 'cycle_no': cycleNo,
      if (registeredCount != null) 'registered_count': registeredCount,
      if (candidateNames != null) 'candidate_names': candidateNames,
    });
  }

  ResultsCompanion copyWith({
    Value<int>? id,
    Value<String>? stationId,
    Value<String>? receivedAt,
    Value<String>? body,
    Value<String>? mac,
    Value<bool>? verified,
    Value<String>? issues,
    Value<String>? tallies,
    Value<int>? voted,
    Value<String>? refs,
    Value<int>? cycleNo,
    Value<int>? registeredCount,
    Value<String>? candidateNames,
  }) {
    return ResultsCompanion(
      id: id ?? this.id,
      stationId: stationId ?? this.stationId,
      receivedAt: receivedAt ?? this.receivedAt,
      body: body ?? this.body,
      mac: mac ?? this.mac,
      verified: verified ?? this.verified,
      issues: issues ?? this.issues,
      tallies: tallies ?? this.tallies,
      voted: voted ?? this.voted,
      refs: refs ?? this.refs,
      cycleNo: cycleNo ?? this.cycleNo,
      registeredCount: registeredCount ?? this.registeredCount,
      candidateNames: candidateNames ?? this.candidateNames,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<String>(receivedAt.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (mac.present) {
      map['mac'] = Variable<String>(mac.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (issues.present) {
      map['issues'] = Variable<String>(issues.value);
    }
    if (tallies.present) {
      map['tallies'] = Variable<String>(tallies.value);
    }
    if (voted.present) {
      map['voted'] = Variable<int>(voted.value);
    }
    if (refs.present) {
      map['refs'] = Variable<String>(refs.value);
    }
    if (cycleNo.present) {
      map['cycle_no'] = Variable<int>(cycleNo.value);
    }
    if (registeredCount.present) {
      map['registered_count'] = Variable<int>(registeredCount.value);
    }
    if (candidateNames.present) {
      map['candidate_names'] = Variable<String>(candidateNames.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResultsCompanion(')
          ..write('id: $id, ')
          ..write('stationId: $stationId, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('body: $body, ')
          ..write('mac: $mac, ')
          ..write('verified: $verified, ')
          ..write('issues: $issues, ')
          ..write('tallies: $tallies, ')
          ..write('voted: $voted, ')
          ..write('refs: $refs, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('registeredCount: $registeredCount, ')
          ..write('candidateNames: $candidateNames')
          ..write(')'))
        .toString();
  }
}

class $AuditEntriesTable extends AuditEntries
    with TableInfo<$AuditEntriesTable, AuditEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMeta = const VerificationMeta('actor');
  @override
  late final GeneratedColumn<String> actor = GeneratedColumn<String>(
    'actor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  @override
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prevHashMeta = const VerificationMeta(
    'prevHash',
  );
  @override
  late final GeneratedColumn<String> prevHash = GeneratedColumn<String>(
    'prev_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryHashMeta = const VerificationMeta(
    'entryHash',
  );
  @override
  late final GeneratedColumn<String> entryHash = GeneratedColumn<String>(
    'entry_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryMacMeta = const VerificationMeta(
    'entryMac',
  );
  @override
  late final GeneratedColumn<String> entryMac = GeneratedColumn<String>(
    'entry_mac',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    actor,
    event,
    detail,
    prevHash,
    entryHash,
    entryMac,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('actor')) {
      context.handle(
        _actorMeta,
        actor.isAcceptableOrUnknown(data['actor']!, _actorMeta),
      );
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    if (data.containsKey('prev_hash')) {
      context.handle(
        _prevHashMeta,
        prevHash.isAcceptableOrUnknown(data['prev_hash']!, _prevHashMeta),
      );
    } else if (isInserting) {
      context.missing(_prevHashMeta);
    }
    if (data.containsKey('entry_hash')) {
      context.handle(
        _entryHashMeta,
        entryHash.isAcceptableOrUnknown(data['entry_hash']!, _entryHashMeta),
      );
    } else if (isInserting) {
      context.missing(_entryHashMeta);
    }
    if (data.containsKey('entry_mac')) {
      context.handle(
        _entryMacMeta,
        entryMac.isAcceptableOrUnknown(data['entry_mac']!, _entryMacMeta),
      );
    } else if (isInserting) {
      context.missing(_entryMacMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}at'],
      )!,
      actor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor'],
      )!,
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
      prevHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prev_hash'],
      )!,
      entryHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_hash'],
      )!,
      entryMac: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_mac'],
      )!,
    );
  }

  @override
  $AuditEntriesTable createAlias(String alias) {
    return $AuditEntriesTable(attachedDatabase, alias);
  }
}

class AuditEntry extends DataClass implements Insertable<AuditEntry> {
  /// Auto-incrementing audit sequence ID.
  final int id;

  /// UTC ISO-8601 timestamp of the audited action.
  final String at;

  /// Username or system actor that triggered the event.
  final String actor;

  /// Event category identifier.
  final String event;

  /// Event metadata/details.
  final String detail;

  /// SHA-256 hex digest of the preceding audit entry (`0` * 64 for row 1).
  final String prevHash;

  /// SHA-256 hex digest linking [prevHash] and this row's payload.
  final String entryHash;

  /// HMAC-SHA256 hex tag authenticating [entryHash].
  final String entryMac;
  const AuditEntry({
    required this.id,
    required this.at,
    required this.actor,
    required this.event,
    required this.detail,
    required this.prevHash,
    required this.entryHash,
    required this.entryMac,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<String>(at);
    map['actor'] = Variable<String>(actor);
    map['event'] = Variable<String>(event);
    map['detail'] = Variable<String>(detail);
    map['prev_hash'] = Variable<String>(prevHash);
    map['entry_hash'] = Variable<String>(entryHash);
    map['entry_mac'] = Variable<String>(entryMac);
    return map;
  }

  AuditEntriesCompanion toCompanion(bool nullToAbsent) {
    return AuditEntriesCompanion(
      id: Value(id),
      at: Value(at),
      actor: Value(actor),
      event: Value(event),
      detail: Value(detail),
      prevHash: Value(prevHash),
      entryHash: Value(entryHash),
      entryMac: Value(entryMac),
    );
  }

  factory AuditEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEntry(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<String>(json['at']),
      actor: serializer.fromJson<String>(json['actor']),
      event: serializer.fromJson<String>(json['event']),
      detail: serializer.fromJson<String>(json['detail']),
      prevHash: serializer.fromJson<String>(json['prevHash']),
      entryHash: serializer.fromJson<String>(json['entryHash']),
      entryMac: serializer.fromJson<String>(json['entryMac']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<String>(at),
      'actor': serializer.toJson<String>(actor),
      'event': serializer.toJson<String>(event),
      'detail': serializer.toJson<String>(detail),
      'prevHash': serializer.toJson<String>(prevHash),
      'entryHash': serializer.toJson<String>(entryHash),
      'entryMac': serializer.toJson<String>(entryMac),
    };
  }

  AuditEntry copyWith({
    int? id,
    String? at,
    String? actor,
    String? event,
    String? detail,
    String? prevHash,
    String? entryHash,
    String? entryMac,
  }) => AuditEntry(
    id: id ?? this.id,
    at: at ?? this.at,
    actor: actor ?? this.actor,
    event: event ?? this.event,
    detail: detail ?? this.detail,
    prevHash: prevHash ?? this.prevHash,
    entryHash: entryHash ?? this.entryHash,
    entryMac: entryMac ?? this.entryMac,
  );
  AuditEntry copyWithCompanion(AuditEntriesCompanion data) {
    return AuditEntry(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      actor: data.actor.present ? data.actor.value : this.actor,
      event: data.event.present ? data.event.value : this.event,
      detail: data.detail.present ? data.detail.value : this.detail,
      prevHash: data.prevHash.present ? data.prevHash.value : this.prevHash,
      entryHash: data.entryHash.present ? data.entryHash.value : this.entryHash,
      entryMac: data.entryMac.present ? data.entryMac.value : this.entryMac,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntry(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('event: $event, ')
          ..write('detail: $detail, ')
          ..write('prevHash: $prevHash, ')
          ..write('entryHash: $entryHash, ')
          ..write('entryMac: $entryMac')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, actor, event, detail, prevHash, entryHash, entryMac);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEntry &&
          other.id == this.id &&
          other.at == this.at &&
          other.actor == this.actor &&
          other.event == this.event &&
          other.detail == this.detail &&
          other.prevHash == this.prevHash &&
          other.entryHash == this.entryHash &&
          other.entryMac == this.entryMac);
}

class AuditEntriesCompanion extends UpdateCompanion<AuditEntry> {
  final Value<int> id;
  final Value<String> at;
  final Value<String> actor;
  final Value<String> event;
  final Value<String> detail;
  final Value<String> prevHash;
  final Value<String> entryHash;
  final Value<String> entryMac;
  const AuditEntriesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.actor = const Value.absent(),
    this.event = const Value.absent(),
    this.detail = const Value.absent(),
    this.prevHash = const Value.absent(),
    this.entryHash = const Value.absent(),
    this.entryMac = const Value.absent(),
  });
  AuditEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String at,
    this.actor = const Value.absent(),
    required String event,
    required String detail,
    required String prevHash,
    required String entryHash,
    required String entryMac,
  }) : at = Value(at),
       event = Value(event),
       detail = Value(detail),
       prevHash = Value(prevHash),
       entryHash = Value(entryHash),
       entryMac = Value(entryMac);
  static Insertable<AuditEntry> custom({
    Expression<int>? id,
    Expression<String>? at,
    Expression<String>? actor,
    Expression<String>? event,
    Expression<String>? detail,
    Expression<String>? prevHash,
    Expression<String>? entryHash,
    Expression<String>? entryMac,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (actor != null) 'actor': actor,
      if (event != null) 'event': event,
      if (detail != null) 'detail': detail,
      if (prevHash != null) 'prev_hash': prevHash,
      if (entryHash != null) 'entry_hash': entryHash,
      if (entryMac != null) 'entry_mac': entryMac,
    });
  }

  AuditEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? at,
    Value<String>? actor,
    Value<String>? event,
    Value<String>? detail,
    Value<String>? prevHash,
    Value<String>? entryHash,
    Value<String>? entryMac,
  }) {
    return AuditEntriesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      actor: actor ?? this.actor,
      event: event ?? this.event,
      detail: detail ?? this.detail,
      prevHash: prevHash ?? this.prevHash,
      entryHash: entryHash ?? this.entryHash,
      entryMac: entryMac ?? this.entryMac,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (actor.present) {
      map['actor'] = Variable<String>(actor.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (prevHash.present) {
      map['prev_hash'] = Variable<String>(prevHash.value);
    }
    if (entryHash.present) {
      map['entry_hash'] = Variable<String>(entryHash.value);
    }
    if (entryMac.present) {
      map['entry_mac'] = Variable<String>(entryMac.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEntriesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('event: $event, ')
          ..write('detail: $detail, ')
          ..write('prevHash: $prevHash, ')
          ..write('entryHash: $entryHash, ')
          ..write('entryMac: $entryMac')
          ..write(')'))
        .toString();
  }
}

class $DeviceLogsTable extends DeviceLogs
    with TableInfo<$DeviceLogsTable, DeviceLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<String> at = GeneratedColumn<String>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMeta = const VerificationMeta('actor');
  @override
  late final GeneratedColumn<String> actor = GeneratedColumn<String>(
    'actor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('info'),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    actor,
    stationId,
    level,
    message,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('actor')) {
      context.handle(
        _actorMeta,
        actor.isAcceptableOrUnknown(data['actor']!, _actorMeta),
      );
    } else if (isInserting) {
      context.missing(_actorMeta);
    }
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}at'],
      )!,
      actor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor'],
      )!,
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      ),
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
    );
  }

  @override
  $DeviceLogsTable createAlias(String alias) {
    return $DeviceLogsTable(attachedDatabase, alias);
  }
}

class DeviceLog extends DataClass implements Insertable<DeviceLog> {
  /// Auto-incrementing log row ID.
  final int id;

  /// UTC ISO-8601 timestamp of the log entry.
  final String at;

  /// Staff username active during the operation.
  final String actor;

  /// Optional station identifier associated with the operation.
  final String? stationId;

  /// Log direction/severity level (e.g. `OUT`, `IN`, `SYS`).
  final String level;

  /// Redacted log message.
  final String message;
  const DeviceLog({
    required this.id,
    required this.at,
    required this.actor,
    this.stationId,
    required this.level,
    required this.message,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<String>(at);
    map['actor'] = Variable<String>(actor);
    if (!nullToAbsent || stationId != null) {
      map['station_id'] = Variable<String>(stationId);
    }
    map['level'] = Variable<String>(level);
    map['message'] = Variable<String>(message);
    return map;
  }

  DeviceLogsCompanion toCompanion(bool nullToAbsent) {
    return DeviceLogsCompanion(
      id: Value(id),
      at: Value(at),
      actor: Value(actor),
      stationId: stationId == null && nullToAbsent
          ? const Value.absent()
          : Value(stationId),
      level: Value(level),
      message: Value(message),
    );
  }

  factory DeviceLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceLog(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<String>(json['at']),
      actor: serializer.fromJson<String>(json['actor']),
      stationId: serializer.fromJson<String?>(json['stationId']),
      level: serializer.fromJson<String>(json['level']),
      message: serializer.fromJson<String>(json['message']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<String>(at),
      'actor': serializer.toJson<String>(actor),
      'stationId': serializer.toJson<String?>(stationId),
      'level': serializer.toJson<String>(level),
      'message': serializer.toJson<String>(message),
    };
  }

  DeviceLog copyWith({
    int? id,
    String? at,
    String? actor,
    Value<String?> stationId = const Value.absent(),
    String? level,
    String? message,
  }) => DeviceLog(
    id: id ?? this.id,
    at: at ?? this.at,
    actor: actor ?? this.actor,
    stationId: stationId.present ? stationId.value : this.stationId,
    level: level ?? this.level,
    message: message ?? this.message,
  );
  DeviceLog copyWithCompanion(DeviceLogsCompanion data) {
    return DeviceLog(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      actor: data.actor.present ? data.actor.value : this.actor,
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      level: data.level.present ? data.level.value : this.level,
      message: data.message.present ? data.message.value : this.message,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceLog(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('stationId: $stationId, ')
          ..write('level: $level, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, actor, stationId, level, message);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceLog &&
          other.id == this.id &&
          other.at == this.at &&
          other.actor == this.actor &&
          other.stationId == this.stationId &&
          other.level == this.level &&
          other.message == this.message);
}

class DeviceLogsCompanion extends UpdateCompanion<DeviceLog> {
  final Value<int> id;
  final Value<String> at;
  final Value<String> actor;
  final Value<String?> stationId;
  final Value<String> level;
  final Value<String> message;
  const DeviceLogsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.actor = const Value.absent(),
    this.stationId = const Value.absent(),
    this.level = const Value.absent(),
    this.message = const Value.absent(),
  });
  DeviceLogsCompanion.insert({
    this.id = const Value.absent(),
    required String at,
    required String actor,
    this.stationId = const Value.absent(),
    this.level = const Value.absent(),
    required String message,
  }) : at = Value(at),
       actor = Value(actor),
       message = Value(message);
  static Insertable<DeviceLog> custom({
    Expression<int>? id,
    Expression<String>? at,
    Expression<String>? actor,
    Expression<String>? stationId,
    Expression<String>? level,
    Expression<String>? message,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (actor != null) 'actor': actor,
      if (stationId != null) 'station_id': stationId,
      if (level != null) 'level': level,
      if (message != null) 'message': message,
    });
  }

  DeviceLogsCompanion copyWith({
    Value<int>? id,
    Value<String>? at,
    Value<String>? actor,
    Value<String?>? stationId,
    Value<String>? level,
    Value<String>? message,
  }) {
    return DeviceLogsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      actor: actor ?? this.actor,
      stationId: stationId ?? this.stationId,
      level: level ?? this.level,
      message: message ?? this.message,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<String>(at.value);
    }
    if (actor.present) {
      map['actor'] = Variable<String>(actor.value);
    }
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceLogsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('stationId: $stationId, ')
          ..write('level: $level, ')
          ..write('message: $message')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordPhcMeta = const VerificationMeta(
    'passwordPhc',
  );
  @override
  late final GeneratedColumn<String> passwordPhc = GeneratedColumn<String>(
    'password_phc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    username,
    passwordPhc,
    role,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('password_phc')) {
      context.handle(
        _passwordPhcMeta,
        passwordPhc.isAcceptableOrUnknown(
          data['password_phc']!,
          _passwordPhcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordPhcMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {username};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      passwordPhc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_phc'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  /// Unique lowercase staff username.
  final String username;

  /// PHC-formatted Argon2id password hash.
  final String passwordPhc;

  /// Assigned RBAC role identifier.
  final String role;

  /// Whether the account is enabled for login.
  final bool isActive;

  /// UTC ISO-8601 account creation timestamp.
  final String createdAt;

  /// UTC ISO-8601 last update timestamp.
  final String updatedAt;
  const User({
    required this.username,
    required this.passwordPhc,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['username'] = Variable<String>(username);
    map['password_phc'] = Variable<String>(passwordPhc);
    map['role'] = Variable<String>(role);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      username: Value(username),
      passwordPhc: Value(passwordPhc),
      role: Value(role),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      username: serializer.fromJson<String>(json['username']),
      passwordPhc: serializer.fromJson<String>(json['passwordPhc']),
      role: serializer.fromJson<String>(json['role']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'username': serializer.toJson<String>(username),
      'passwordPhc': serializer.toJson<String>(passwordPhc),
      'role': serializer.toJson<String>(role),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  User copyWith({
    String? username,
    String? passwordPhc,
    String? role,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) => User(
    username: username ?? this.username,
    passwordPhc: passwordPhc ?? this.passwordPhc,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      username: data.username.present ? data.username.value : this.username,
      passwordPhc: data.passwordPhc.present
          ? data.passwordPhc.value
          : this.passwordPhc,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('username: $username, ')
          ..write('passwordPhc: $passwordPhc, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(username, passwordPhc, role, isActive, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.username == this.username &&
          other.passwordPhc == this.passwordPhc &&
          other.role == this.role &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> username;
  final Value<String> passwordPhc;
  final Value<String> role;
  final Value<bool> isActive;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.username = const Value.absent(),
    this.passwordPhc = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String username,
    required String passwordPhc,
    required String role,
    this.isActive = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       passwordPhc = Value(passwordPhc),
       role = Value(role),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<User> custom({
    Expression<String>? username,
    Expression<String>? passwordPhc,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (username != null) 'username': username,
      if (passwordPhc != null) 'password_phc': passwordPhc,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? username,
    Value<String>? passwordPhc,
    Value<String>? role,
    Value<bool>? isActive,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      username: username ?? this.username,
      passwordPhc: passwordPhc ?? this.passwordPhc,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (passwordPhc.present) {
      map['password_phc'] = Variable<String>(passwordPhc.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('username: $username, ')
          ..write('passwordPhc: $passwordPhc, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuthSessionsTable extends AuthSessions
    with TableInfo<$AuthSessionsTable, AuthSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (username)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<String> expiresAt = GeneratedColumn<String>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<String> revokedAt = GeneratedColumn<String>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tokenHash,
    username,
    createdAt,
    expiresAt,
    revokedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'auth_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tokenHash};
  @override
  AuthSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthSession(
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_at'],
      )!,
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revoked_at'],
      ),
    );
  }

  @override
  $AuthSessionsTable createAlias(String alias) {
    return $AuthSessionsTable(attachedDatabase, alias);
  }
}

class AuthSession extends DataClass implements Insertable<AuthSession> {
  /// SHA-256 hex hash of the client session token.
  final String tokenHash;

  /// Owning username referencing [Users.username].
  final String username;

  /// UTC ISO-8601 creation timestamp.
  final String createdAt;

  /// UTC ISO-8601 expiration timestamp.
  final String expiresAt;

  /// UTC ISO-8601 revocation timestamp, or `null` if active.
  final String? revokedAt;
  const AuthSession({
    required this.tokenHash,
    required this.username,
    required this.createdAt,
    required this.expiresAt,
    this.revokedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['token_hash'] = Variable<String>(tokenHash);
    map['username'] = Variable<String>(username);
    map['created_at'] = Variable<String>(createdAt);
    map['expires_at'] = Variable<String>(expiresAt);
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<String>(revokedAt);
    }
    return map;
  }

  AuthSessionsCompanion toCompanion(bool nullToAbsent) {
    return AuthSessionsCompanion(
      tokenHash: Value(tokenHash),
      username: Value(username),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
    );
  }

  factory AuthSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthSession(
      tokenHash: serializer.fromJson<String>(json['tokenHash']),
      username: serializer.fromJson<String>(json['username']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      expiresAt: serializer.fromJson<String>(json['expiresAt']),
      revokedAt: serializer.fromJson<String?>(json['revokedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tokenHash': serializer.toJson<String>(tokenHash),
      'username': serializer.toJson<String>(username),
      'createdAt': serializer.toJson<String>(createdAt),
      'expiresAt': serializer.toJson<String>(expiresAt),
      'revokedAt': serializer.toJson<String?>(revokedAt),
    };
  }

  AuthSession copyWith({
    String? tokenHash,
    String? username,
    String? createdAt,
    String? expiresAt,
    Value<String?> revokedAt = const Value.absent(),
  }) => AuthSession(
    tokenHash: tokenHash ?? this.tokenHash,
    username: username ?? this.username,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
  );
  AuthSession copyWithCompanion(AuthSessionsCompanion data) {
    return AuthSession(
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      username: data.username.present ? data.username.value : this.username,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthSession(')
          ..write('tokenHash: $tokenHash, ')
          ..write('username: $username, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('revokedAt: $revokedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(tokenHash, username, createdAt, expiresAt, revokedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthSession &&
          other.tokenHash == this.tokenHash &&
          other.username == this.username &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.revokedAt == this.revokedAt);
}

class AuthSessionsCompanion extends UpdateCompanion<AuthSession> {
  final Value<String> tokenHash;
  final Value<String> username;
  final Value<String> createdAt;
  final Value<String> expiresAt;
  final Value<String?> revokedAt;
  final Value<int> rowid;
  const AuthSessionsCompanion({
    this.tokenHash = const Value.absent(),
    this.username = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuthSessionsCompanion.insert({
    required String tokenHash,
    required String username,
    required String createdAt,
    required String expiresAt,
    this.revokedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tokenHash = Value(tokenHash),
       username = Value(username),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt);
  static Insertable<AuthSession> custom({
    Expression<String>? tokenHash,
    Expression<String>? username,
    Expression<String>? createdAt,
    Expression<String>? expiresAt,
    Expression<String>? revokedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tokenHash != null) 'token_hash': tokenHash,
      if (username != null) 'username': username,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuthSessionsCompanion copyWith({
    Value<String>? tokenHash,
    Value<String>? username,
    Value<String>? createdAt,
    Value<String>? expiresAt,
    Value<String?>? revokedAt,
    Value<int>? rowid,
  }) {
    return AuthSessionsCompanion(
      tokenHash: tokenHash ?? this.tokenHash,
      username: username ?? this.username,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      revokedAt: revokedAt ?? this.revokedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<String>(expiresAt.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<String>(revokedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthSessionsCompanion(')
          ..write('tokenHash: $tokenHash, ')
          ..write('username: $username, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BiometricRegistryMetaTable extends BiometricRegistryMeta
    with TableInfo<$BiometricRegistryMetaTable, BiometricRegistryMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BiometricRegistryMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonMeta = const VerificationMeta(
    'singleton',
  );
  @override
  late final GeneratedColumn<int> singleton = GeneratedColumn<int>(
    'singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [singleton, revision];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'biometric_registry_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<BiometricRegistryMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton')) {
      context.handle(
        _singletonMeta,
        singleton.isAcceptableOrUnknown(data['singleton']!, _singletonMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singleton};
  @override
  BiometricRegistryMetaRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BiometricRegistryMetaRow(
      singleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $BiometricRegistryMetaTable createAlias(String alias) {
    return $BiometricRegistryMetaTable(attachedDatabase, alias);
  }
}

class BiometricRegistryMetaRow extends DataClass
    implements Insertable<BiometricRegistryMetaRow> {
  /// Singleton primary key (`1`).
  final int singleton;

  /// Monotonically incremented revision for duplicate-check concurrency.
  final int revision;
  const BiometricRegistryMetaRow({
    required this.singleton,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton'] = Variable<int>(singleton);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  BiometricRegistryMetaCompanion toCompanion(bool nullToAbsent) {
    return BiometricRegistryMetaCompanion(
      singleton: Value(singleton),
      revision: Value(revision),
    );
  }

  factory BiometricRegistryMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BiometricRegistryMetaRow(
      singleton: serializer.fromJson<int>(json['singleton']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singleton': serializer.toJson<int>(singleton),
      'revision': serializer.toJson<int>(revision),
    };
  }

  BiometricRegistryMetaRow copyWith({int? singleton, int? revision}) =>
      BiometricRegistryMetaRow(
        singleton: singleton ?? this.singleton,
        revision: revision ?? this.revision,
      );
  BiometricRegistryMetaRow copyWithCompanion(
    BiometricRegistryMetaCompanion data,
  ) {
    return BiometricRegistryMetaRow(
      singleton: data.singleton.present ? data.singleton.value : this.singleton,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BiometricRegistryMetaRow(')
          ..write('singleton: $singleton, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(singleton, revision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BiometricRegistryMetaRow &&
          other.singleton == this.singleton &&
          other.revision == this.revision);
}

class BiometricRegistryMetaCompanion
    extends UpdateCompanion<BiometricRegistryMetaRow> {
  final Value<int> singleton;
  final Value<int> revision;
  const BiometricRegistryMetaCompanion({
    this.singleton = const Value.absent(),
    this.revision = const Value.absent(),
  });
  BiometricRegistryMetaCompanion.insert({
    this.singleton = const Value.absent(),
    required int revision,
  }) : revision = Value(revision);
  static Insertable<BiometricRegistryMetaRow> custom({
    Expression<int>? singleton,
    Expression<int>? revision,
  }) {
    return RawValuesInsertable({
      if (singleton != null) 'singleton': singleton,
      if (revision != null) 'revision': revision,
    });
  }

  BiometricRegistryMetaCompanion copyWith({
    Value<int>? singleton,
    Value<int>? revision,
  }) {
    return BiometricRegistryMetaCompanion(
      singleton: singleton ?? this.singleton,
      revision: revision ?? this.revision,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singleton.present) {
      map['singleton'] = Variable<int>(singleton.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BiometricRegistryMetaCompanion(')
          ..write('singleton: $singleton, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }
}

class $StationCyclesTable extends StationCycles
    with TableInfo<$StationCyclesTable, StationCycle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StationCyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleNoMeta = const VerificationMeta(
    'cycleNo',
  );
  @override
  late final GeneratedColumn<int> cycleNo = GeneratedColumn<int>(
    'cycle_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<String> openedAt = GeneratedColumn<String>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<String> completedAt = GeneratedColumn<String>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<String> archivedAt = GeneratedColumn<String>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  static const VerificationMeta _registeredCountMeta = const VerificationMeta(
    'registeredCount',
  );
  @override
  late final GeneratedColumn<int> registeredCount = GeneratedColumn<int>(
    'registered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _candidateNamesMeta = const VerificationMeta(
    'candidateNames',
  );
  @override
  late final GeneratedColumn<String> candidateNames = GeneratedColumn<String>(
    'candidate_names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  @override
  late final GeneratedColumn<int> resultId = GeneratedColumn<int>(
    'result_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reuseDelayMinutesMeta = const VerificationMeta(
    'reuseDelayMinutes',
  );
  @override
  late final GeneratedColumn<int> reuseDelayMinutes = GeneratedColumn<int>(
    'reuse_delay_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _keyEncMeta = const VerificationMeta('keyEnc');
  @override
  late final GeneratedColumn<Uint8List> keyEnc = GeneratedColumn<Uint8List>(
    'key_enc',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    stationId,
    cycleNo,
    openedAt,
    completedAt,
    archivedAt,
    status,
    registeredCount,
    candidateNames,
    resultId,
    reuseDelayMinutes,
    keyEnc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'station_cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<StationCycle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('cycle_no')) {
      context.handle(
        _cycleNoMeta,
        cycleNo.isAcceptableOrUnknown(data['cycle_no']!, _cycleNoMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleNoMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('registered_count')) {
      context.handle(
        _registeredCountMeta,
        registeredCount.isAcceptableOrUnknown(
          data['registered_count']!,
          _registeredCountMeta,
        ),
      );
    }
    if (data.containsKey('candidate_names')) {
      context.handle(
        _candidateNamesMeta,
        candidateNames.isAcceptableOrUnknown(
          data['candidate_names']!,
          _candidateNamesMeta,
        ),
      );
    }
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    }
    if (data.containsKey('reuse_delay_minutes')) {
      context.handle(
        _reuseDelayMinutesMeta,
        reuseDelayMinutes.isAcceptableOrUnknown(
          data['reuse_delay_minutes']!,
          _reuseDelayMinutesMeta,
        ),
      );
    }
    if (data.containsKey('key_enc')) {
      context.handle(
        _keyEncMeta,
        keyEnc.isAcceptableOrUnknown(data['key_enc']!, _keyEncMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId, cycleNo};
  @override
  StationCycle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StationCycle(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      cycleNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_no'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opened_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_at'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      registeredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}registered_count'],
      )!,
      candidateNames: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}candidate_names'],
      )!,
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}result_id'],
      ),
      reuseDelayMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reuse_delay_minutes'],
      )!,
      keyEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}key_enc'],
      ),
    );
  }

  @override
  $StationCyclesTable createAlias(String alias) {
    return $StationCyclesTable(attachedDatabase, alias);
  }
}

class StationCycle extends DataClass implements Insertable<StationCycle> {
  /// Foreign station identifier.
  final String stationId;

  /// 1-based cycle number.
  final int cycleNo;

  /// UTC ISO-8601 timestamp when the cycle opened.
  final String openedAt;

  /// UTC ISO-8601 timestamp when a verified result closed the cycle.
  final String? completedAt;

  /// UTC ISO-8601 timestamp when the cycle was archived.
  final String? archivedAt;

  /// Cycle lifecycle status (`draft`, `loaded`, `result_received`, `archived`).
  final String status;

  /// Registered voter count in this cycle.
  final int registeredCount;

  /// JSON-encoded candidate names for this cycle.
  final String candidateNames;

  /// Associated [Results.id] when completed.
  final int? resultId;

  /// Configured reuse delay in minutes for this cycle.
  final int reuseDelayMinutes;

  /// AES-256-GCM sealed 32-byte station key for this cycle.
  final Uint8List? keyEnc;
  const StationCycle({
    required this.stationId,
    required this.cycleNo,
    required this.openedAt,
    this.completedAt,
    this.archivedAt,
    required this.status,
    required this.registeredCount,
    required this.candidateNames,
    this.resultId,
    required this.reuseDelayMinutes,
    this.keyEnc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['cycle_no'] = Variable<int>(cycleNo);
    map['opened_at'] = Variable<String>(openedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<String>(completedAt);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<String>(archivedAt);
    }
    map['status'] = Variable<String>(status);
    map['registered_count'] = Variable<int>(registeredCount);
    map['candidate_names'] = Variable<String>(candidateNames);
    if (!nullToAbsent || resultId != null) {
      map['result_id'] = Variable<int>(resultId);
    }
    map['reuse_delay_minutes'] = Variable<int>(reuseDelayMinutes);
    if (!nullToAbsent || keyEnc != null) {
      map['key_enc'] = Variable<Uint8List>(keyEnc);
    }
    return map;
  }

  StationCyclesCompanion toCompanion(bool nullToAbsent) {
    return StationCyclesCompanion(
      stationId: Value(stationId),
      cycleNo: Value(cycleNo),
      openedAt: Value(openedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      status: Value(status),
      registeredCount: Value(registeredCount),
      candidateNames: Value(candidateNames),
      resultId: resultId == null && nullToAbsent
          ? const Value.absent()
          : Value(resultId),
      reuseDelayMinutes: Value(reuseDelayMinutes),
      keyEnc: keyEnc == null && nullToAbsent
          ? const Value.absent()
          : Value(keyEnc),
    );
  }

  factory StationCycle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StationCycle(
      stationId: serializer.fromJson<String>(json['stationId']),
      cycleNo: serializer.fromJson<int>(json['cycleNo']),
      openedAt: serializer.fromJson<String>(json['openedAt']),
      completedAt: serializer.fromJson<String?>(json['completedAt']),
      archivedAt: serializer.fromJson<String?>(json['archivedAt']),
      status: serializer.fromJson<String>(json['status']),
      registeredCount: serializer.fromJson<int>(json['registeredCount']),
      candidateNames: serializer.fromJson<String>(json['candidateNames']),
      resultId: serializer.fromJson<int?>(json['resultId']),
      reuseDelayMinutes: serializer.fromJson<int>(json['reuseDelayMinutes']),
      keyEnc: serializer.fromJson<Uint8List?>(json['keyEnc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'cycleNo': serializer.toJson<int>(cycleNo),
      'openedAt': serializer.toJson<String>(openedAt),
      'completedAt': serializer.toJson<String?>(completedAt),
      'archivedAt': serializer.toJson<String?>(archivedAt),
      'status': serializer.toJson<String>(status),
      'registeredCount': serializer.toJson<int>(registeredCount),
      'candidateNames': serializer.toJson<String>(candidateNames),
      'resultId': serializer.toJson<int?>(resultId),
      'reuseDelayMinutes': serializer.toJson<int>(reuseDelayMinutes),
      'keyEnc': serializer.toJson<Uint8List?>(keyEnc),
    };
  }

  StationCycle copyWith({
    String? stationId,
    int? cycleNo,
    String? openedAt,
    Value<String?> completedAt = const Value.absent(),
    Value<String?> archivedAt = const Value.absent(),
    String? status,
    int? registeredCount,
    String? candidateNames,
    Value<int?> resultId = const Value.absent(),
    int? reuseDelayMinutes,
    Value<Uint8List?> keyEnc = const Value.absent(),
  }) => StationCycle(
    stationId: stationId ?? this.stationId,
    cycleNo: cycleNo ?? this.cycleNo,
    openedAt: openedAt ?? this.openedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    status: status ?? this.status,
    registeredCount: registeredCount ?? this.registeredCount,
    candidateNames: candidateNames ?? this.candidateNames,
    resultId: resultId.present ? resultId.value : this.resultId,
    reuseDelayMinutes: reuseDelayMinutes ?? this.reuseDelayMinutes,
    keyEnc: keyEnc.present ? keyEnc.value : this.keyEnc,
  );
  StationCycle copyWithCompanion(StationCyclesCompanion data) {
    return StationCycle(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      cycleNo: data.cycleNo.present ? data.cycleNo.value : this.cycleNo,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      status: data.status.present ? data.status.value : this.status,
      registeredCount: data.registeredCount.present
          ? data.registeredCount.value
          : this.registeredCount,
      candidateNames: data.candidateNames.present
          ? data.candidateNames.value
          : this.candidateNames,
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      reuseDelayMinutes: data.reuseDelayMinutes.present
          ? data.reuseDelayMinutes.value
          : this.reuseDelayMinutes,
      keyEnc: data.keyEnc.present ? data.keyEnc.value : this.keyEnc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StationCycle(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('openedAt: $openedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('status: $status, ')
          ..write('registeredCount: $registeredCount, ')
          ..write('candidateNames: $candidateNames, ')
          ..write('resultId: $resultId, ')
          ..write('reuseDelayMinutes: $reuseDelayMinutes, ')
          ..write('keyEnc: $keyEnc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stationId,
    cycleNo,
    openedAt,
    completedAt,
    archivedAt,
    status,
    registeredCount,
    candidateNames,
    resultId,
    reuseDelayMinutes,
    $driftBlobEquality.hash(keyEnc),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StationCycle &&
          other.stationId == this.stationId &&
          other.cycleNo == this.cycleNo &&
          other.openedAt == this.openedAt &&
          other.completedAt == this.completedAt &&
          other.archivedAt == this.archivedAt &&
          other.status == this.status &&
          other.registeredCount == this.registeredCount &&
          other.candidateNames == this.candidateNames &&
          other.resultId == this.resultId &&
          other.reuseDelayMinutes == this.reuseDelayMinutes &&
          $driftBlobEquality.equals(other.keyEnc, this.keyEnc));
}

class StationCyclesCompanion extends UpdateCompanion<StationCycle> {
  final Value<String> stationId;
  final Value<int> cycleNo;
  final Value<String> openedAt;
  final Value<String?> completedAt;
  final Value<String?> archivedAt;
  final Value<String> status;
  final Value<int> registeredCount;
  final Value<String> candidateNames;
  final Value<int?> resultId;
  final Value<int> reuseDelayMinutes;
  final Value<Uint8List?> keyEnc;
  final Value<int> rowid;
  const StationCyclesCompanion({
    this.stationId = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.registeredCount = const Value.absent(),
    this.candidateNames = const Value.absent(),
    this.resultId = const Value.absent(),
    this.reuseDelayMinutes = const Value.absent(),
    this.keyEnc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StationCyclesCompanion.insert({
    required String stationId,
    required int cycleNo,
    required String openedAt,
    this.completedAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.registeredCount = const Value.absent(),
    this.candidateNames = const Value.absent(),
    this.resultId = const Value.absent(),
    this.reuseDelayMinutes = const Value.absent(),
    this.keyEnc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       cycleNo = Value(cycleNo),
       openedAt = Value(openedAt);
  static Insertable<StationCycle> custom({
    Expression<String>? stationId,
    Expression<int>? cycleNo,
    Expression<String>? openedAt,
    Expression<String>? completedAt,
    Expression<String>? archivedAt,
    Expression<String>? status,
    Expression<int>? registeredCount,
    Expression<String>? candidateNames,
    Expression<int>? resultId,
    Expression<int>? reuseDelayMinutes,
    Expression<Uint8List>? keyEnc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (cycleNo != null) 'cycle_no': cycleNo,
      if (openedAt != null) 'opened_at': openedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (status != null) 'status': status,
      if (registeredCount != null) 'registered_count': registeredCount,
      if (candidateNames != null) 'candidate_names': candidateNames,
      if (resultId != null) 'result_id': resultId,
      if (reuseDelayMinutes != null) 'reuse_delay_minutes': reuseDelayMinutes,
      if (keyEnc != null) 'key_enc': keyEnc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StationCyclesCompanion copyWith({
    Value<String>? stationId,
    Value<int>? cycleNo,
    Value<String>? openedAt,
    Value<String?>? completedAt,
    Value<String?>? archivedAt,
    Value<String>? status,
    Value<int>? registeredCount,
    Value<String>? candidateNames,
    Value<int?>? resultId,
    Value<int>? reuseDelayMinutes,
    Value<Uint8List?>? keyEnc,
    Value<int>? rowid,
  }) {
    return StationCyclesCompanion(
      stationId: stationId ?? this.stationId,
      cycleNo: cycleNo ?? this.cycleNo,
      openedAt: openedAt ?? this.openedAt,
      completedAt: completedAt ?? this.completedAt,
      archivedAt: archivedAt ?? this.archivedAt,
      status: status ?? this.status,
      registeredCount: registeredCount ?? this.registeredCount,
      candidateNames: candidateNames ?? this.candidateNames,
      resultId: resultId ?? this.resultId,
      reuseDelayMinutes: reuseDelayMinutes ?? this.reuseDelayMinutes,
      keyEnc: keyEnc ?? this.keyEnc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (cycleNo.present) {
      map['cycle_no'] = Variable<int>(cycleNo.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<String>(openedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<String>(completedAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(archivedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (registeredCount.present) {
      map['registered_count'] = Variable<int>(registeredCount.value);
    }
    if (candidateNames.present) {
      map['candidate_names'] = Variable<String>(candidateNames.value);
    }
    if (resultId.present) {
      map['result_id'] = Variable<int>(resultId.value);
    }
    if (reuseDelayMinutes.present) {
      map['reuse_delay_minutes'] = Variable<int>(reuseDelayMinutes.value);
    }
    if (keyEnc.present) {
      map['key_enc'] = Variable<Uint8List>(keyEnc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StationCyclesCompanion(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('openedAt: $openedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('status: $status, ')
          ..write('registeredCount: $registeredCount, ')
          ..write('candidateNames: $candidateNames, ')
          ..write('resultId: $resultId, ')
          ..write('reuseDelayMinutes: $reuseDelayMinutes, ')
          ..write('keyEnc: $keyEnc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArchivedVotersTable extends ArchivedVoters
    with TableInfo<$ArchivedVotersTable, ArchivedVoter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArchivedVotersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleNoMeta = const VerificationMeta(
    'cycleNo',
  );
  @override
  late final GeneratedColumn<int> cycleNo = GeneratedColumn<int>(
    'cycle_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voterIdMeta = const VerificationMeta(
    'voterId',
  );
  @override
  late final GeneratedColumn<String> voterId = GeneratedColumn<String>(
    'voter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dobMeta = const VerificationMeta('dob');
  @override
  late final GeneratedColumn<String> dob = GeneratedColumn<String>(
    'dob',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _templateEncMeta = const VerificationMeta(
    'templateEnc',
  );
  @override
  late final GeneratedColumn<Uint8List> templateEnc =
      GeneratedColumn<Uint8List>(
        'template_enc',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _enrolledAtMeta = const VerificationMeta(
    'enrolledAt',
  );
  @override
  late final GeneratedColumn<String> enrolledAt = GeneratedColumn<String>(
    'enrolled_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<String> archivedAt = GeneratedColumn<String>(
    'archived_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    stationId,
    cycleNo,
    ref,
    name,
    voterId,
    dob,
    gender,
    templateEnc,
    enrolledAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'archived_voters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArchivedVoter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('cycle_no')) {
      context.handle(
        _cycleNoMeta,
        cycleNo.isAcceptableOrUnknown(data['cycle_no']!, _cycleNoMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleNoMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    } else if (isInserting) {
      context.missing(_refMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('voter_id')) {
      context.handle(
        _voterIdMeta,
        voterId.isAcceptableOrUnknown(data['voter_id']!, _voterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_voterIdMeta);
    }
    if (data.containsKey('dob')) {
      context.handle(
        _dobMeta,
        dob.isAcceptableOrUnknown(data['dob']!, _dobMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('template_enc')) {
      context.handle(
        _templateEncMeta,
        templateEnc.isAcceptableOrUnknown(
          data['template_enc']!,
          _templateEncMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateEncMeta);
    }
    if (data.containsKey('enrolled_at')) {
      context.handle(
        _enrolledAtMeta,
        enrolledAt.isAcceptableOrUnknown(data['enrolled_at']!, _enrolledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_enrolledAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_archivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId, cycleNo, ref};
  @override
  ArchivedVoter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArchivedVoter(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      cycleNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_no'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      voterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voter_id'],
      )!,
      dob: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dob'],
      ),
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      templateEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}template_enc'],
      )!,
      enrolledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enrolled_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at'],
      )!,
    );
  }

  @override
  $ArchivedVotersTable createAlias(String alias) {
    return $ArchivedVotersTable(attachedDatabase, alias);
  }
}

class ArchivedVoter extends DataClass implements Insertable<ArchivedVoter> {
  /// Station identifier.
  final String stationId;

  /// Cycle number from which the voter was archived.
  final int cycleNo;

  /// Station-local voter reference.
  final String ref;

  /// Voter full name.
  final String name;

  /// External voter identifier.
  final String voterId;

  /// Optional date of birth string.
  final String? dob;

  /// Optional gender string.
  final String? gender;

  /// Sealed fingerprint template carried over into the archive.
  final Uint8List templateEnc;

  /// Original enrollment timestamp.
  final String enrolledAt;

  /// UTC ISO-8601 archival timestamp.
  final String archivedAt;
  const ArchivedVoter({
    required this.stationId,
    required this.cycleNo,
    required this.ref,
    required this.name,
    required this.voterId,
    this.dob,
    this.gender,
    required this.templateEnc,
    required this.enrolledAt,
    required this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['cycle_no'] = Variable<int>(cycleNo);
    map['ref'] = Variable<String>(ref);
    map['name'] = Variable<String>(name);
    map['voter_id'] = Variable<String>(voterId);
    if (!nullToAbsent || dob != null) {
      map['dob'] = Variable<String>(dob);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    map['template_enc'] = Variable<Uint8List>(templateEnc);
    map['enrolled_at'] = Variable<String>(enrolledAt);
    map['archived_at'] = Variable<String>(archivedAt);
    return map;
  }

  ArchivedVotersCompanion toCompanion(bool nullToAbsent) {
    return ArchivedVotersCompanion(
      stationId: Value(stationId),
      cycleNo: Value(cycleNo),
      ref: Value(ref),
      name: Value(name),
      voterId: Value(voterId),
      dob: dob == null && nullToAbsent ? const Value.absent() : Value(dob),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      templateEnc: Value(templateEnc),
      enrolledAt: Value(enrolledAt),
      archivedAt: Value(archivedAt),
    );
  }

  factory ArchivedVoter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArchivedVoter(
      stationId: serializer.fromJson<String>(json['stationId']),
      cycleNo: serializer.fromJson<int>(json['cycleNo']),
      ref: serializer.fromJson<String>(json['ref']),
      name: serializer.fromJson<String>(json['name']),
      voterId: serializer.fromJson<String>(json['voterId']),
      dob: serializer.fromJson<String?>(json['dob']),
      gender: serializer.fromJson<String?>(json['gender']),
      templateEnc: serializer.fromJson<Uint8List>(json['templateEnc']),
      enrolledAt: serializer.fromJson<String>(json['enrolledAt']),
      archivedAt: serializer.fromJson<String>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'cycleNo': serializer.toJson<int>(cycleNo),
      'ref': serializer.toJson<String>(ref),
      'name': serializer.toJson<String>(name),
      'voterId': serializer.toJson<String>(voterId),
      'dob': serializer.toJson<String?>(dob),
      'gender': serializer.toJson<String?>(gender),
      'templateEnc': serializer.toJson<Uint8List>(templateEnc),
      'enrolledAt': serializer.toJson<String>(enrolledAt),
      'archivedAt': serializer.toJson<String>(archivedAt),
    };
  }

  ArchivedVoter copyWith({
    String? stationId,
    int? cycleNo,
    String? ref,
    String? name,
    String? voterId,
    Value<String?> dob = const Value.absent(),
    Value<String?> gender = const Value.absent(),
    Uint8List? templateEnc,
    String? enrolledAt,
    String? archivedAt,
  }) => ArchivedVoter(
    stationId: stationId ?? this.stationId,
    cycleNo: cycleNo ?? this.cycleNo,
    ref: ref ?? this.ref,
    name: name ?? this.name,
    voterId: voterId ?? this.voterId,
    dob: dob.present ? dob.value : this.dob,
    gender: gender.present ? gender.value : this.gender,
    templateEnc: templateEnc ?? this.templateEnc,
    enrolledAt: enrolledAt ?? this.enrolledAt,
    archivedAt: archivedAt ?? this.archivedAt,
  );
  ArchivedVoter copyWithCompanion(ArchivedVotersCompanion data) {
    return ArchivedVoter(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      cycleNo: data.cycleNo.present ? data.cycleNo.value : this.cycleNo,
      ref: data.ref.present ? data.ref.value : this.ref,
      name: data.name.present ? data.name.value : this.name,
      voterId: data.voterId.present ? data.voterId.value : this.voterId,
      dob: data.dob.present ? data.dob.value : this.dob,
      gender: data.gender.present ? data.gender.value : this.gender,
      templateEnc: data.templateEnc.present
          ? data.templateEnc.value
          : this.templateEnc,
      enrolledAt: data.enrolledAt.present
          ? data.enrolledAt.value
          : this.enrolledAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArchivedVoter(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('ref: $ref, ')
          ..write('name: $name, ')
          ..write('voterId: $voterId, ')
          ..write('dob: $dob, ')
          ..write('gender: $gender, ')
          ..write('templateEnc: $templateEnc, ')
          ..write('enrolledAt: $enrolledAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    stationId,
    cycleNo,
    ref,
    name,
    voterId,
    dob,
    gender,
    $driftBlobEquality.hash(templateEnc),
    enrolledAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArchivedVoter &&
          other.stationId == this.stationId &&
          other.cycleNo == this.cycleNo &&
          other.ref == this.ref &&
          other.name == this.name &&
          other.voterId == this.voterId &&
          other.dob == this.dob &&
          other.gender == this.gender &&
          $driftBlobEquality.equals(other.templateEnc, this.templateEnc) &&
          other.enrolledAt == this.enrolledAt &&
          other.archivedAt == this.archivedAt);
}

class ArchivedVotersCompanion extends UpdateCompanion<ArchivedVoter> {
  final Value<String> stationId;
  final Value<int> cycleNo;
  final Value<String> ref;
  final Value<String> name;
  final Value<String> voterId;
  final Value<String?> dob;
  final Value<String?> gender;
  final Value<Uint8List> templateEnc;
  final Value<String> enrolledAt;
  final Value<String> archivedAt;
  final Value<int> rowid;
  const ArchivedVotersCompanion({
    this.stationId = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.ref = const Value.absent(),
    this.name = const Value.absent(),
    this.voterId = const Value.absent(),
    this.dob = const Value.absent(),
    this.gender = const Value.absent(),
    this.templateEnc = const Value.absent(),
    this.enrolledAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArchivedVotersCompanion.insert({
    required String stationId,
    required int cycleNo,
    required String ref,
    required String name,
    required String voterId,
    this.dob = const Value.absent(),
    this.gender = const Value.absent(),
    required Uint8List templateEnc,
    required String enrolledAt,
    required String archivedAt,
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       cycleNo = Value(cycleNo),
       ref = Value(ref),
       name = Value(name),
       voterId = Value(voterId),
       templateEnc = Value(templateEnc),
       enrolledAt = Value(enrolledAt),
       archivedAt = Value(archivedAt);
  static Insertable<ArchivedVoter> custom({
    Expression<String>? stationId,
    Expression<int>? cycleNo,
    Expression<String>? ref,
    Expression<String>? name,
    Expression<String>? voterId,
    Expression<String>? dob,
    Expression<String>? gender,
    Expression<Uint8List>? templateEnc,
    Expression<String>? enrolledAt,
    Expression<String>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (cycleNo != null) 'cycle_no': cycleNo,
      if (ref != null) 'ref': ref,
      if (name != null) 'name': name,
      if (voterId != null) 'voter_id': voterId,
      if (dob != null) 'dob': dob,
      if (gender != null) 'gender': gender,
      if (templateEnc != null) 'template_enc': templateEnc,
      if (enrolledAt != null) 'enrolled_at': enrolledAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArchivedVotersCompanion copyWith({
    Value<String>? stationId,
    Value<int>? cycleNo,
    Value<String>? ref,
    Value<String>? name,
    Value<String>? voterId,
    Value<String?>? dob,
    Value<String?>? gender,
    Value<Uint8List>? templateEnc,
    Value<String>? enrolledAt,
    Value<String>? archivedAt,
    Value<int>? rowid,
  }) {
    return ArchivedVotersCompanion(
      stationId: stationId ?? this.stationId,
      cycleNo: cycleNo ?? this.cycleNo,
      ref: ref ?? this.ref,
      name: name ?? this.name,
      voterId: voterId ?? this.voterId,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      templateEnc: templateEnc ?? this.templateEnc,
      enrolledAt: enrolledAt ?? this.enrolledAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (cycleNo.present) {
      map['cycle_no'] = Variable<int>(cycleNo.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (voterId.present) {
      map['voter_id'] = Variable<String>(voterId.value);
    }
    if (dob.present) {
      map['dob'] = Variable<String>(dob.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (templateEnc.present) {
      map['template_enc'] = Variable<Uint8List>(templateEnc.value);
    }
    if (enrolledAt.present) {
      map['enrolled_at'] = Variable<String>(enrolledAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<String>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArchivedVotersCompanion(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('ref: $ref, ')
          ..write('name: $name, ')
          ..write('voterId: $voterId, ')
          ..write('dob: $dob, ')
          ..write('gender: $gender, ')
          ..write('templateEnc: $templateEnc, ')
          ..write('enrolledAt: $enrolledAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArchivedCandidatesTable extends ArchivedCandidates
    with TableInfo<$ArchivedCandidatesTable, ArchivedCandidate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArchivedCandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stationIdMeta = const VerificationMeta(
    'stationId',
  );
  @override
  late final GeneratedColumn<String> stationId = GeneratedColumn<String>(
    'station_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cycleNoMeta = const VerificationMeta(
    'cycleNo',
  );
  @override
  late final GeneratedColumn<int> cycleNo = GeneratedColumn<int>(
    'cycle_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [stationId, cycleNo, position, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'archived_candidates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArchivedCandidate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('station_id')) {
      context.handle(
        _stationIdMeta,
        stationId.isAcceptableOrUnknown(data['station_id']!, _stationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stationIdMeta);
    }
    if (data.containsKey('cycle_no')) {
      context.handle(
        _cycleNoMeta,
        cycleNo.isAcceptableOrUnknown(data['cycle_no']!, _cycleNoMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleNoMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stationId, cycleNo, position};
  @override
  ArchivedCandidate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArchivedCandidate(
      stationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}station_id'],
      )!,
      cycleNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_no'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ArchivedCandidatesTable createAlias(String alias) {
    return $ArchivedCandidatesTable(attachedDatabase, alias);
  }
}

class ArchivedCandidate extends DataClass
    implements Insertable<ArchivedCandidate> {
  /// Station identifier.
  final String stationId;

  /// Archived cycle number.
  final int cycleNo;

  /// 1-based candidate button position.
  final int position;

  /// Candidate name.
  final String name;
  const ArchivedCandidate({
    required this.stationId,
    required this.cycleNo,
    required this.position,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['station_id'] = Variable<String>(stationId);
    map['cycle_no'] = Variable<int>(cycleNo);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    return map;
  }

  ArchivedCandidatesCompanion toCompanion(bool nullToAbsent) {
    return ArchivedCandidatesCompanion(
      stationId: Value(stationId),
      cycleNo: Value(cycleNo),
      position: Value(position),
      name: Value(name),
    );
  }

  factory ArchivedCandidate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArchivedCandidate(
      stationId: serializer.fromJson<String>(json['stationId']),
      cycleNo: serializer.fromJson<int>(json['cycleNo']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stationId': serializer.toJson<String>(stationId),
      'cycleNo': serializer.toJson<int>(cycleNo),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
    };
  }

  ArchivedCandidate copyWith({
    String? stationId,
    int? cycleNo,
    int? position,
    String? name,
  }) => ArchivedCandidate(
    stationId: stationId ?? this.stationId,
    cycleNo: cycleNo ?? this.cycleNo,
    position: position ?? this.position,
    name: name ?? this.name,
  );
  ArchivedCandidate copyWithCompanion(ArchivedCandidatesCompanion data) {
    return ArchivedCandidate(
      stationId: data.stationId.present ? data.stationId.value : this.stationId,
      cycleNo: data.cycleNo.present ? data.cycleNo.value : this.cycleNo,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArchivedCandidate(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('position: $position, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stationId, cycleNo, position, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArchivedCandidate &&
          other.stationId == this.stationId &&
          other.cycleNo == this.cycleNo &&
          other.position == this.position &&
          other.name == this.name);
}

class ArchivedCandidatesCompanion extends UpdateCompanion<ArchivedCandidate> {
  final Value<String> stationId;
  final Value<int> cycleNo;
  final Value<int> position;
  final Value<String> name;
  final Value<int> rowid;
  const ArchivedCandidatesCompanion({
    this.stationId = const Value.absent(),
    this.cycleNo = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArchivedCandidatesCompanion.insert({
    required String stationId,
    required int cycleNo,
    required int position,
    required String name,
    this.rowid = const Value.absent(),
  }) : stationId = Value(stationId),
       cycleNo = Value(cycleNo),
       position = Value(position),
       name = Value(name);
  static Insertable<ArchivedCandidate> custom({
    Expression<String>? stationId,
    Expression<int>? cycleNo,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stationId != null) 'station_id': stationId,
      if (cycleNo != null) 'cycle_no': cycleNo,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArchivedCandidatesCompanion copyWith({
    Value<String>? stationId,
    Value<int>? cycleNo,
    Value<int>? position,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ArchivedCandidatesCompanion(
      stationId: stationId ?? this.stationId,
      cycleNo: cycleNo ?? this.cycleNo,
      position: position ?? this.position,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stationId.present) {
      map['station_id'] = Variable<String>(stationId.value);
    }
    if (cycleNo.present) {
      map['cycle_no'] = Variable<int>(cycleNo.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArchivedCandidatesCompanion(')
          ..write('stationId: $stationId, ')
          ..write('cycleNo: $cycleNo, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PairedDevicesTable extends PairedDevices
    with TableInfo<$PairedDevicesTable, PairedDevice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PairedDevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyEncMeta = const VerificationMeta('keyEnc');
  @override
  late final GeneratedColumn<Uint8List> keyEnc = GeneratedColumn<Uint8List>(
    'key_enc',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairedAtMeta = const VerificationMeta(
    'pairedAt',
  );
  @override
  late final GeneratedColumn<String> pairedAt = GeneratedColumn<String>(
    'paired_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pairedByMeta = const VerificationMeta(
    'pairedBy',
  );
  @override
  late final GeneratedColumn<String> pairedBy = GeneratedColumn<String>(
    'paired_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta(
    'lastSeenAt',
  );
  @override
  late final GeneratedColumn<String> lastSeenAt = GeneratedColumn<String>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPortMeta = const VerificationMeta(
    'lastPort',
  );
  @override
  late final GeneratedColumn<String> lastPort = GeneratedColumn<String>(
    'last_port',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRevokedMeta = const VerificationMeta(
    'isRevoked',
  );
  @override
  late final GeneratedColumn<bool> isRevoked = GeneratedColumn<bool>(
    'is_revoked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_revoked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    keyEnc,
    pairedAt,
    pairedBy,
    lastSeenAt,
    lastPort,
    isRevoked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'paired_devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PairedDevice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('key_enc')) {
      context.handle(
        _keyEncMeta,
        keyEnc.isAcceptableOrUnknown(data['key_enc']!, _keyEncMeta),
      );
    } else if (isInserting) {
      context.missing(_keyEncMeta);
    }
    if (data.containsKey('paired_at')) {
      context.handle(
        _pairedAtMeta,
        pairedAt.isAcceptableOrUnknown(data['paired_at']!, _pairedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pairedAtMeta);
    }
    if (data.containsKey('paired_by')) {
      context.handle(
        _pairedByMeta,
        pairedBy.isAcceptableOrUnknown(data['paired_by']!, _pairedByMeta),
      );
    } else if (isInserting) {
      context.missing(_pairedByMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(
        _lastSeenAtMeta,
        lastSeenAt.isAcceptableOrUnknown(
          data['last_seen_at']!,
          _lastSeenAtMeta,
        ),
      );
    }
    if (data.containsKey('last_port')) {
      context.handle(
        _lastPortMeta,
        lastPort.isAcceptableOrUnknown(data['last_port']!, _lastPortMeta),
      );
    }
    if (data.containsKey('is_revoked')) {
      context.handle(
        _isRevokedMeta,
        isRevoked.isAcceptableOrUnknown(data['is_revoked']!, _isRevokedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  PairedDevice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PairedDevice(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      keyEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}key_enc'],
      )!,
      pairedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_at'],
      )!,
      pairedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_by'],
      )!,
      lastSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_seen_at'],
      ),
      lastPort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_port'],
      ),
      isRevoked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_revoked'],
      )!,
    );
  }

  @override
  $PairedDevicesTable createAlias(String alias) {
    return $PairedDevicesTable(attachedDatabase, alias);
  }
}

class PairedDevice extends DataClass implements Insertable<PairedDevice> {
  /// Unique paired device identifier.
  final String deviceId;

  /// AES-256-GCM sealed 32-byte Device Master Key (`dmk`).
  final Uint8List keyEnc;

  /// UTC ISO-8601 pairing timestamp.
  final String pairedAt;

  /// Username of the administrator who paired the device.
  final String pairedBy;

  /// UTC ISO-8601 timestamp of the last authenticated connection.
  final String? lastSeenAt;

  /// Last host serial port observed for this device.
  final String? lastPort;

  /// Whether an administrator has revoked trust for this device.
  final bool isRevoked;
  const PairedDevice({
    required this.deviceId,
    required this.keyEnc,
    required this.pairedAt,
    required this.pairedBy,
    this.lastSeenAt,
    this.lastPort,
    required this.isRevoked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['key_enc'] = Variable<Uint8List>(keyEnc);
    map['paired_at'] = Variable<String>(pairedAt);
    map['paired_by'] = Variable<String>(pairedBy);
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<String>(lastSeenAt);
    }
    if (!nullToAbsent || lastPort != null) {
      map['last_port'] = Variable<String>(lastPort);
    }
    map['is_revoked'] = Variable<bool>(isRevoked);
    return map;
  }

  PairedDevicesCompanion toCompanion(bool nullToAbsent) {
    return PairedDevicesCompanion(
      deviceId: Value(deviceId),
      keyEnc: Value(keyEnc),
      pairedAt: Value(pairedAt),
      pairedBy: Value(pairedBy),
      lastSeenAt: lastSeenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeenAt),
      lastPort: lastPort == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPort),
      isRevoked: Value(isRevoked),
    );
  }

  factory PairedDevice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PairedDevice(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      keyEnc: serializer.fromJson<Uint8List>(json['keyEnc']),
      pairedAt: serializer.fromJson<String>(json['pairedAt']),
      pairedBy: serializer.fromJson<String>(json['pairedBy']),
      lastSeenAt: serializer.fromJson<String?>(json['lastSeenAt']),
      lastPort: serializer.fromJson<String?>(json['lastPort']),
      isRevoked: serializer.fromJson<bool>(json['isRevoked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'keyEnc': serializer.toJson<Uint8List>(keyEnc),
      'pairedAt': serializer.toJson<String>(pairedAt),
      'pairedBy': serializer.toJson<String>(pairedBy),
      'lastSeenAt': serializer.toJson<String?>(lastSeenAt),
      'lastPort': serializer.toJson<String?>(lastPort),
      'isRevoked': serializer.toJson<bool>(isRevoked),
    };
  }

  PairedDevice copyWith({
    String? deviceId,
    Uint8List? keyEnc,
    String? pairedAt,
    String? pairedBy,
    Value<String?> lastSeenAt = const Value.absent(),
    Value<String?> lastPort = const Value.absent(),
    bool? isRevoked,
  }) => PairedDevice(
    deviceId: deviceId ?? this.deviceId,
    keyEnc: keyEnc ?? this.keyEnc,
    pairedAt: pairedAt ?? this.pairedAt,
    pairedBy: pairedBy ?? this.pairedBy,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
    lastPort: lastPort.present ? lastPort.value : this.lastPort,
    isRevoked: isRevoked ?? this.isRevoked,
  );
  PairedDevice copyWithCompanion(PairedDevicesCompanion data) {
    return PairedDevice(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      keyEnc: data.keyEnc.present ? data.keyEnc.value : this.keyEnc,
      pairedAt: data.pairedAt.present ? data.pairedAt.value : this.pairedAt,
      pairedBy: data.pairedBy.present ? data.pairedBy.value : this.pairedBy,
      lastSeenAt: data.lastSeenAt.present
          ? data.lastSeenAt.value
          : this.lastSeenAt,
      lastPort: data.lastPort.present ? data.lastPort.value : this.lastPort,
      isRevoked: data.isRevoked.present ? data.isRevoked.value : this.isRevoked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PairedDevice(')
          ..write('deviceId: $deviceId, ')
          ..write('keyEnc: $keyEnc, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('pairedBy: $pairedBy, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastPort: $lastPort, ')
          ..write('isRevoked: $isRevoked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    $driftBlobEquality.hash(keyEnc),
    pairedAt,
    pairedBy,
    lastSeenAt,
    lastPort,
    isRevoked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PairedDevice &&
          other.deviceId == this.deviceId &&
          $driftBlobEquality.equals(other.keyEnc, this.keyEnc) &&
          other.pairedAt == this.pairedAt &&
          other.pairedBy == this.pairedBy &&
          other.lastSeenAt == this.lastSeenAt &&
          other.lastPort == this.lastPort &&
          other.isRevoked == this.isRevoked);
}

class PairedDevicesCompanion extends UpdateCompanion<PairedDevice> {
  final Value<String> deviceId;
  final Value<Uint8List> keyEnc;
  final Value<String> pairedAt;
  final Value<String> pairedBy;
  final Value<String?> lastSeenAt;
  final Value<String?> lastPort;
  final Value<bool> isRevoked;
  final Value<int> rowid;
  const PairedDevicesCompanion({
    this.deviceId = const Value.absent(),
    this.keyEnc = const Value.absent(),
    this.pairedAt = const Value.absent(),
    this.pairedBy = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.lastPort = const Value.absent(),
    this.isRevoked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PairedDevicesCompanion.insert({
    required String deviceId,
    required Uint8List keyEnc,
    required String pairedAt,
    required String pairedBy,
    this.lastSeenAt = const Value.absent(),
    this.lastPort = const Value.absent(),
    this.isRevoked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       keyEnc = Value(keyEnc),
       pairedAt = Value(pairedAt),
       pairedBy = Value(pairedBy);
  static Insertable<PairedDevice> custom({
    Expression<String>? deviceId,
    Expression<Uint8List>? keyEnc,
    Expression<String>? pairedAt,
    Expression<String>? pairedBy,
    Expression<String>? lastSeenAt,
    Expression<String>? lastPort,
    Expression<bool>? isRevoked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (keyEnc != null) 'key_enc': keyEnc,
      if (pairedAt != null) 'paired_at': pairedAt,
      if (pairedBy != null) 'paired_by': pairedBy,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (lastPort != null) 'last_port': lastPort,
      if (isRevoked != null) 'is_revoked': isRevoked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PairedDevicesCompanion copyWith({
    Value<String>? deviceId,
    Value<Uint8List>? keyEnc,
    Value<String>? pairedAt,
    Value<String>? pairedBy,
    Value<String?>? lastSeenAt,
    Value<String?>? lastPort,
    Value<bool>? isRevoked,
    Value<int>? rowid,
  }) {
    return PairedDevicesCompanion(
      deviceId: deviceId ?? this.deviceId,
      keyEnc: keyEnc ?? this.keyEnc,
      pairedAt: pairedAt ?? this.pairedAt,
      pairedBy: pairedBy ?? this.pairedBy,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      lastPort: lastPort ?? this.lastPort,
      isRevoked: isRevoked ?? this.isRevoked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (keyEnc.present) {
      map['key_enc'] = Variable<Uint8List>(keyEnc.value);
    }
    if (pairedAt.present) {
      map['paired_at'] = Variable<String>(pairedAt.value);
    }
    if (pairedBy.present) {
      map['paired_by'] = Variable<String>(pairedBy.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<String>(lastSeenAt.value);
    }
    if (lastPort.present) {
      map['last_port'] = Variable<String>(lastPort.value);
    }
    if (isRevoked.present) {
      map['is_revoked'] = Variable<bool>(isRevoked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PairedDevicesCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('keyEnc: $keyEnc, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('pairedBy: $pairedBy, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('lastPort: $lastPort, ')
          ..write('isRevoked: $isRevoked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$EvmDatabase extends GeneratedDatabase {
  _$EvmDatabase(QueryExecutor e) : super(e);
  $EvmDatabaseManager get managers => $EvmDatabaseManager(this);
  late final $StationsTable stations = $StationsTable(this);
  late final $CandidatesTable candidates = $CandidatesTable(this);
  late final $VotersTable voters = $VotersTable(this);
  late final $ResultsTable results = $ResultsTable(this);
  late final $AuditEntriesTable auditEntries = $AuditEntriesTable(this);
  late final $DeviceLogsTable deviceLogs = $DeviceLogsTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $AuthSessionsTable authSessions = $AuthSessionsTable(this);
  late final $BiometricRegistryMetaTable biometricRegistryMeta =
      $BiometricRegistryMetaTable(this);
  late final $StationCyclesTable stationCycles = $StationCyclesTable(this);
  late final $ArchivedVotersTable archivedVoters = $ArchivedVotersTable(this);
  late final $ArchivedCandidatesTable archivedCandidates =
      $ArchivedCandidatesTable(this);
  late final $PairedDevicesTable pairedDevices = $PairedDevicesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    stations,
    candidates,
    voters,
    results,
    auditEntries,
    deviceLogs,
    users,
    authSessions,
    biometricRegistryMeta,
    stationCycles,
    archivedVoters,
    archivedCandidates,
    pairedDevices,
  ];
}

typedef $$StationsTableCreateCompanionBuilder =
    StationsCompanion Function({
      required String stationId,
      required String name,
      required Uint8List keyEnc,
      Value<String> status,
      required String createdAt,
      Value<String?> loadedAt,
      Value<int> reuseDelayMinutes,
      Value<String?> lockedAt,
      Value<String?> unlockAt,
      Value<int> cycleNo,
      Value<bool> manualLock,
      Value<int> rowid,
    });
typedef $$StationsTableUpdateCompanionBuilder =
    StationsCompanion Function({
      Value<String> stationId,
      Value<String> name,
      Value<Uint8List> keyEnc,
      Value<String> status,
      Value<String> createdAt,
      Value<String?> loadedAt,
      Value<int> reuseDelayMinutes,
      Value<String?> lockedAt,
      Value<String?> unlockAt,
      Value<int> cycleNo,
      Value<bool> manualLock,
      Value<int> rowid,
    });

class $$StationsTableFilterComposer
    extends Composer<_$EvmDatabase, $StationsTable> {
  $$StationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lockedAt => $composableBuilder(
    column: $table.lockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unlockAt => $composableBuilder(
    column: $table.unlockAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get manualLock => $composableBuilder(
    column: $table.manualLock,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StationsTableOrderingComposer
    extends Composer<_$EvmDatabase, $StationsTable> {
  $$StationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loadedAt => $composableBuilder(
    column: $table.loadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lockedAt => $composableBuilder(
    column: $table.lockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unlockAt => $composableBuilder(
    column: $table.unlockAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get manualLock => $composableBuilder(
    column: $table.manualLock,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StationsTableAnnotationComposer
    extends Composer<_$EvmDatabase, $StationsTable> {
  $$StationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<Uint8List> get keyEnc =>
      $composableBuilder(column: $table.keyEnc, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => column);

  GeneratedColumn<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lockedAt =>
      $composableBuilder(column: $table.lockedAt, builder: (column) => column);

  GeneratedColumn<String> get unlockAt =>
      $composableBuilder(column: $table.unlockAt, builder: (column) => column);

  GeneratedColumn<int> get cycleNo =>
      $composableBuilder(column: $table.cycleNo, builder: (column) => column);

  GeneratedColumn<bool> get manualLock => $composableBuilder(
    column: $table.manualLock,
    builder: (column) => column,
  );
}

class $$StationsTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $StationsTable,
          Station,
          $$StationsTableFilterComposer,
          $$StationsTableOrderingComposer,
          $$StationsTableAnnotationComposer,
          $$StationsTableCreateCompanionBuilder,
          $$StationsTableUpdateCompanionBuilder,
          (Station, BaseReferences<_$EvmDatabase, $StationsTable, Station>),
          Station,
          PrefetchHooks Function()
        > {
  $$StationsTableTableManager(_$EvmDatabase db, $StationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Uint8List> keyEnc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String?> loadedAt = const Value.absent(),
                Value<int> reuseDelayMinutes = const Value.absent(),
                Value<String?> lockedAt = const Value.absent(),
                Value<String?> unlockAt = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<bool> manualLock = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationsCompanion(
                stationId: stationId,
                name: name,
                keyEnc: keyEnc,
                status: status,
                createdAt: createdAt,
                loadedAt: loadedAt,
                reuseDelayMinutes: reuseDelayMinutes,
                lockedAt: lockedAt,
                unlockAt: unlockAt,
                cycleNo: cycleNo,
                manualLock: manualLock,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required String name,
                required Uint8List keyEnc,
                Value<String> status = const Value.absent(),
                required String createdAt,
                Value<String?> loadedAt = const Value.absent(),
                Value<int> reuseDelayMinutes = const Value.absent(),
                Value<String?> lockedAt = const Value.absent(),
                Value<String?> unlockAt = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<bool> manualLock = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationsCompanion.insert(
                stationId: stationId,
                name: name,
                keyEnc: keyEnc,
                status: status,
                createdAt: createdAt,
                loadedAt: loadedAt,
                reuseDelayMinutes: reuseDelayMinutes,
                lockedAt: lockedAt,
                unlockAt: unlockAt,
                cycleNo: cycleNo,
                manualLock: manualLock,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StationsTable, Station>(table),
                  BaseReferences<_$EvmDatabase, $StationsTable, Station>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StationsTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $StationsTable,
      Station,
      $$StationsTableFilterComposer,
      $$StationsTableOrderingComposer,
      $$StationsTableAnnotationComposer,
      $$StationsTableCreateCompanionBuilder,
      $$StationsTableUpdateCompanionBuilder,
      (Station, BaseReferences<_$EvmDatabase, $StationsTable, Station>),
      Station,
      PrefetchHooks Function()
    >;
typedef $$CandidatesTableCreateCompanionBuilder =
    CandidatesCompanion Function({
      required String stationId,
      required int position,
      required String name,
      Value<int> rowid,
    });
typedef $$CandidatesTableUpdateCompanionBuilder =
    CandidatesCompanion Function({
      Value<String> stationId,
      Value<int> position,
      Value<String> name,
      Value<int> rowid,
    });

class $$CandidatesTableFilterComposer
    extends Composer<_$EvmDatabase, $CandidatesTable> {
  $$CandidatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CandidatesTableOrderingComposer
    extends Composer<_$EvmDatabase, $CandidatesTable> {
  $$CandidatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CandidatesTableAnnotationComposer
    extends Composer<_$EvmDatabase, $CandidatesTable> {
  $$CandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$CandidatesTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $CandidatesTable,
          Candidate,
          $$CandidatesTableFilterComposer,
          $$CandidatesTableOrderingComposer,
          $$CandidatesTableAnnotationComposer,
          $$CandidatesTableCreateCompanionBuilder,
          $$CandidatesTableUpdateCompanionBuilder,
          (
            Candidate,
            BaseReferences<_$EvmDatabase, $CandidatesTable, Candidate>,
          ),
          Candidate,
          PrefetchHooks Function()
        > {
  $$CandidatesTableTableManager(_$EvmDatabase db, $CandidatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CandidatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CandidatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CandidatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CandidatesCompanion(
                stationId: stationId,
                position: position,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required int position,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => CandidatesCompanion.insert(
                stationId: stationId,
                position: position,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CandidatesTable, Candidate>(table),
                  BaseReferences<_$EvmDatabase, $CandidatesTable, Candidate>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CandidatesTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $CandidatesTable,
      Candidate,
      $$CandidatesTableFilterComposer,
      $$CandidatesTableOrderingComposer,
      $$CandidatesTableAnnotationComposer,
      $$CandidatesTableCreateCompanionBuilder,
      $$CandidatesTableUpdateCompanionBuilder,
      (Candidate, BaseReferences<_$EvmDatabase, $CandidatesTable, Candidate>),
      Candidate,
      PrefetchHooks Function()
    >;
typedef $$VotersTableCreateCompanionBuilder =
    VotersCompanion Function({
      required String stationId,
      required String ref,
      required String name,
      required String voterId,
      Value<String?> dob,
      Value<String?> gender,
      required Uint8List templateEnc,
      required String enrolledAt,
      Value<int> rowid,
    });
typedef $$VotersTableUpdateCompanionBuilder =
    VotersCompanion Function({
      Value<String> stationId,
      Value<String> ref,
      Value<String> name,
      Value<String> voterId,
      Value<String?> dob,
      Value<String?> gender,
      Value<Uint8List> templateEnc,
      Value<String> enrolledAt,
      Value<int> rowid,
    });

class $$VotersTableFilterComposer
    extends Composer<_$EvmDatabase, $VotersTable> {
  $$VotersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voterId => $composableBuilder(
    column: $table.voterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VotersTableOrderingComposer
    extends Composer<_$EvmDatabase, $VotersTable> {
  $$VotersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voterId => $composableBuilder(
    column: $table.voterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VotersTableAnnotationComposer
    extends Composer<_$EvmDatabase, $VotersTable> {
  $$VotersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get voterId =>
      $composableBuilder(column: $table.voterId, builder: (column) => column);

  GeneratedColumn<String> get dob =>
      $composableBuilder(column: $table.dob, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => column,
  );
}

class $$VotersTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $VotersTable,
          Voter,
          $$VotersTableFilterComposer,
          $$VotersTableOrderingComposer,
          $$VotersTableAnnotationComposer,
          $$VotersTableCreateCompanionBuilder,
          $$VotersTableUpdateCompanionBuilder,
          (Voter, BaseReferences<_$EvmDatabase, $VotersTable, Voter>),
          Voter,
          PrefetchHooks Function()
        > {
  $$VotersTableTableManager(_$EvmDatabase db, $VotersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VotersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VotersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VotersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> voterId = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<Uint8List> templateEnc = const Value.absent(),
                Value<String> enrolledAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VotersCompanion(
                stationId: stationId,
                ref: ref,
                name: name,
                voterId: voterId,
                dob: dob,
                gender: gender,
                templateEnc: templateEnc,
                enrolledAt: enrolledAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required String ref,
                required String name,
                required String voterId,
                Value<String?> dob = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                required Uint8List templateEnc,
                required String enrolledAt,
                Value<int> rowid = const Value.absent(),
              }) => VotersCompanion.insert(
                stationId: stationId,
                ref: ref,
                name: name,
                voterId: voterId,
                dob: dob,
                gender: gender,
                templateEnc: templateEnc,
                enrolledAt: enrolledAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VotersTable, Voter>(table),
                  BaseReferences<_$EvmDatabase, $VotersTable, Voter>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VotersTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $VotersTable,
      Voter,
      $$VotersTableFilterComposer,
      $$VotersTableOrderingComposer,
      $$VotersTableAnnotationComposer,
      $$VotersTableCreateCompanionBuilder,
      $$VotersTableUpdateCompanionBuilder,
      (Voter, BaseReferences<_$EvmDatabase, $VotersTable, Voter>),
      Voter,
      PrefetchHooks Function()
    >;
typedef $$ResultsTableCreateCompanionBuilder =
    ResultsCompanion Function({
      Value<int> id,
      required String stationId,
      required String receivedAt,
      required String body,
      required String mac,
      required bool verified,
      required String issues,
      required String tallies,
      required int voted,
      required String refs,
      Value<int> cycleNo,
      Value<int> registeredCount,
      Value<String> candidateNames,
    });
typedef $$ResultsTableUpdateCompanionBuilder =
    ResultsCompanion Function({
      Value<int> id,
      Value<String> stationId,
      Value<String> receivedAt,
      Value<String> body,
      Value<String> mac,
      Value<bool> verified,
      Value<String> issues,
      Value<String> tallies,
      Value<int> voted,
      Value<String> refs,
      Value<int> cycleNo,
      Value<int> registeredCount,
      Value<String> candidateNames,
    });

class $$ResultsTableFilterComposer
    extends Composer<_$EvmDatabase, $ResultsTable> {
  $$ResultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issues => $composableBuilder(
    column: $table.issues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tallies => $composableBuilder(
    column: $table.tallies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voted => $composableBuilder(
    column: $table.voted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refs => $composableBuilder(
    column: $table.refs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResultsTableOrderingComposer
    extends Composer<_$EvmDatabase, $ResultsTable> {
  $$ResultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mac => $composableBuilder(
    column: $table.mac,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issues => $composableBuilder(
    column: $table.issues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tallies => $composableBuilder(
    column: $table.tallies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voted => $composableBuilder(
    column: $table.voted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refs => $composableBuilder(
    column: $table.refs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResultsTableAnnotationComposer
    extends Composer<_$EvmDatabase, $ResultsTable> {
  $$ResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<String> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get mac =>
      $composableBuilder(column: $table.mac, builder: (column) => column);

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<String> get issues =>
      $composableBuilder(column: $table.issues, builder: (column) => column);

  GeneratedColumn<String> get tallies =>
      $composableBuilder(column: $table.tallies, builder: (column) => column);

  GeneratedColumn<int> get voted =>
      $composableBuilder(column: $table.voted, builder: (column) => column);

  GeneratedColumn<String> get refs =>
      $composableBuilder(column: $table.refs, builder: (column) => column);

  GeneratedColumn<int> get cycleNo =>
      $composableBuilder(column: $table.cycleNo, builder: (column) => column);

  GeneratedColumn<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => column,
  );
}

class $$ResultsTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $ResultsTable,
          Result,
          $$ResultsTableFilterComposer,
          $$ResultsTableOrderingComposer,
          $$ResultsTableAnnotationComposer,
          $$ResultsTableCreateCompanionBuilder,
          $$ResultsTableUpdateCompanionBuilder,
          (Result, BaseReferences<_$EvmDatabase, $ResultsTable, Result>),
          Result,
          PrefetchHooks Function()
        > {
  $$ResultsTableTableManager(_$EvmDatabase db, $ResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> stationId = const Value.absent(),
                Value<String> receivedAt = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> mac = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<String> issues = const Value.absent(),
                Value<String> tallies = const Value.absent(),
                Value<int> voted = const Value.absent(),
                Value<String> refs = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<int> registeredCount = const Value.absent(),
                Value<String> candidateNames = const Value.absent(),
              }) => ResultsCompanion(
                id: id,
                stationId: stationId,
                receivedAt: receivedAt,
                body: body,
                mac: mac,
                verified: verified,
                issues: issues,
                tallies: tallies,
                voted: voted,
                refs: refs,
                cycleNo: cycleNo,
                registeredCount: registeredCount,
                candidateNames: candidateNames,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String stationId,
                required String receivedAt,
                required String body,
                required String mac,
                required bool verified,
                required String issues,
                required String tallies,
                required int voted,
                required String refs,
                Value<int> cycleNo = const Value.absent(),
                Value<int> registeredCount = const Value.absent(),
                Value<String> candidateNames = const Value.absent(),
              }) => ResultsCompanion.insert(
                id: id,
                stationId: stationId,
                receivedAt: receivedAt,
                body: body,
                mac: mac,
                verified: verified,
                issues: issues,
                tallies: tallies,
                voted: voted,
                refs: refs,
                cycleNo: cycleNo,
                registeredCount: registeredCount,
                candidateNames: candidateNames,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResultsTable, Result>(table),
                  BaseReferences<_$EvmDatabase, $ResultsTable, Result>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $ResultsTable,
      Result,
      $$ResultsTableFilterComposer,
      $$ResultsTableOrderingComposer,
      $$ResultsTableAnnotationComposer,
      $$ResultsTableCreateCompanionBuilder,
      $$ResultsTableUpdateCompanionBuilder,
      (Result, BaseReferences<_$EvmDatabase, $ResultsTable, Result>),
      Result,
      PrefetchHooks Function()
    >;
typedef $$AuditEntriesTableCreateCompanionBuilder =
    AuditEntriesCompanion Function({
      Value<int> id,
      required String at,
      Value<String> actor,
      required String event,
      required String detail,
      required String prevHash,
      required String entryHash,
      required String entryMac,
    });
typedef $$AuditEntriesTableUpdateCompanionBuilder =
    AuditEntriesCompanion Function({
      Value<int> id,
      Value<String> at,
      Value<String> actor,
      Value<String> event,
      Value<String> detail,
      Value<String> prevHash,
      Value<String> entryHash,
      Value<String> entryMac,
    });

class $$AuditEntriesTableFilterComposer
    extends Composer<_$EvmDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prevHash => $composableBuilder(
    column: $table.prevHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryHash => $composableBuilder(
    column: $table.entryHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryMac => $composableBuilder(
    column: $table.entryMac,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEntriesTableOrderingComposer
    extends Composer<_$EvmDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prevHash => $composableBuilder(
    column: $table.prevHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryHash => $composableBuilder(
    column: $table.entryHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryMac => $composableBuilder(
    column: $table.entryMac,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEntriesTableAnnotationComposer
    extends Composer<_$EvmDatabase, $AuditEntriesTable> {
  $$AuditEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get actor =>
      $composableBuilder(column: $table.actor, builder: (column) => column);

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get prevHash =>
      $composableBuilder(column: $table.prevHash, builder: (column) => column);

  GeneratedColumn<String> get entryHash =>
      $composableBuilder(column: $table.entryHash, builder: (column) => column);

  GeneratedColumn<String> get entryMac =>
      $composableBuilder(column: $table.entryMac, builder: (column) => column);
}

class $$AuditEntriesTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $AuditEntriesTable,
          AuditEntry,
          $$AuditEntriesTableFilterComposer,
          $$AuditEntriesTableOrderingComposer,
          $$AuditEntriesTableAnnotationComposer,
          $$AuditEntriesTableCreateCompanionBuilder,
          $$AuditEntriesTableUpdateCompanionBuilder,
          (
            AuditEntry,
            BaseReferences<_$EvmDatabase, $AuditEntriesTable, AuditEntry>,
          ),
          AuditEntry,
          PrefetchHooks Function()
        > {
  $$AuditEntriesTableTableManager(_$EvmDatabase db, $AuditEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> at = const Value.absent(),
                Value<String> actor = const Value.absent(),
                Value<String> event = const Value.absent(),
                Value<String> detail = const Value.absent(),
                Value<String> prevHash = const Value.absent(),
                Value<String> entryHash = const Value.absent(),
                Value<String> entryMac = const Value.absent(),
              }) => AuditEntriesCompanion(
                id: id,
                at: at,
                actor: actor,
                event: event,
                detail: detail,
                prevHash: prevHash,
                entryHash: entryHash,
                entryMac: entryMac,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String at,
                Value<String> actor = const Value.absent(),
                required String event,
                required String detail,
                required String prevHash,
                required String entryHash,
                required String entryMac,
              }) => AuditEntriesCompanion.insert(
                id: id,
                at: at,
                actor: actor,
                event: event,
                detail: detail,
                prevHash: prevHash,
                entryHash: entryHash,
                entryMac: entryMac,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditEntriesTable, AuditEntry>(table),
                  BaseReferences<_$EvmDatabase, $AuditEntriesTable, AuditEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $AuditEntriesTable,
      AuditEntry,
      $$AuditEntriesTableFilterComposer,
      $$AuditEntriesTableOrderingComposer,
      $$AuditEntriesTableAnnotationComposer,
      $$AuditEntriesTableCreateCompanionBuilder,
      $$AuditEntriesTableUpdateCompanionBuilder,
      (
        AuditEntry,
        BaseReferences<_$EvmDatabase, $AuditEntriesTable, AuditEntry>,
      ),
      AuditEntry,
      PrefetchHooks Function()
    >;
typedef $$DeviceLogsTableCreateCompanionBuilder =
    DeviceLogsCompanion Function({
      Value<int> id,
      required String at,
      required String actor,
      Value<String?> stationId,
      Value<String> level,
      required String message,
    });
typedef $$DeviceLogsTableUpdateCompanionBuilder =
    DeviceLogsCompanion Function({
      Value<int> id,
      Value<String> at,
      Value<String> actor,
      Value<String?> stationId,
      Value<String> level,
      Value<String> message,
    });

class $$DeviceLogsTableFilterComposer
    extends Composer<_$EvmDatabase, $DeviceLogsTable> {
  $$DeviceLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceLogsTableOrderingComposer
    extends Composer<_$EvmDatabase, $DeviceLogsTable> {
  $$DeviceLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceLogsTableAnnotationComposer
    extends Composer<_$EvmDatabase, $DeviceLogsTable> {
  $$DeviceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get actor =>
      $composableBuilder(column: $table.actor, builder: (column) => column);

  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);
}

class $$DeviceLogsTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $DeviceLogsTable,
          DeviceLog,
          $$DeviceLogsTableFilterComposer,
          $$DeviceLogsTableOrderingComposer,
          $$DeviceLogsTableAnnotationComposer,
          $$DeviceLogsTableCreateCompanionBuilder,
          $$DeviceLogsTableUpdateCompanionBuilder,
          (
            DeviceLog,
            BaseReferences<_$EvmDatabase, $DeviceLogsTable, DeviceLog>,
          ),
          DeviceLog,
          PrefetchHooks Function()
        > {
  $$DeviceLogsTableTableManager(_$EvmDatabase db, $DeviceLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> at = const Value.absent(),
                Value<String> actor = const Value.absent(),
                Value<String?> stationId = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<String> message = const Value.absent(),
              }) => DeviceLogsCompanion(
                id: id,
                at: at,
                actor: actor,
                stationId: stationId,
                level: level,
                message: message,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String at,
                required String actor,
                Value<String?> stationId = const Value.absent(),
                Value<String> level = const Value.absent(),
                required String message,
              }) => DeviceLogsCompanion.insert(
                id: id,
                at: at,
                actor: actor,
                stationId: stationId,
                level: level,
                message: message,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceLogsTable, DeviceLog>(table),
                  BaseReferences<_$EvmDatabase, $DeviceLogsTable, DeviceLog>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $DeviceLogsTable,
      DeviceLog,
      $$DeviceLogsTableFilterComposer,
      $$DeviceLogsTableOrderingComposer,
      $$DeviceLogsTableAnnotationComposer,
      $$DeviceLogsTableCreateCompanionBuilder,
      $$DeviceLogsTableUpdateCompanionBuilder,
      (DeviceLog, BaseReferences<_$EvmDatabase, $DeviceLogsTable, DeviceLog>),
      DeviceLog,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      required String username,
      required String passwordPhc,
      required String role,
      Value<bool> isActive,
      required String createdAt,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<String> username,
      Value<String> passwordPhc,
      Value<String> role,
      Value<bool> isActive,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$UsersTableReferences
    extends BaseReferences<_$EvmDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AuthSessionsTable, List<AuthSession>>
  _authSessionsRefsTable(_$EvmDatabase db) => MultiTypedResultKey.fromTable(
    db.authSessions,
    aliasName: 'users__username__auth_sessions__username',
  );

  $$AuthSessionsTableProcessedTableManager get authSessionsRefs {
    final manager = $$AuthSessionsTableTableManager($_db, $_db.authSessions)
        .filter(
          (f) =>
              f.username.username.sqlEquals($_itemColumn<String>('username')!),
        );

    final cache = $_typedResult.readTableOrNull(_authSessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$EvmDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordPhc => $composableBuilder(
    column: $table.passwordPhc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> authSessionsRefs(
    Expression<bool> Function($$AuthSessionsTableFilterComposer f) f,
  ) {
    final $$AuthSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.username,
      referencedTable: $db.authSessions,
      getReferencedColumn: (t) => t.username,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuthSessionsTableFilterComposer(
            $db: $db,
            $table: $db.authSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$EvmDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordPhc => $composableBuilder(
    column: $table.passwordPhc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$EvmDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get passwordPhc => $composableBuilder(
    column: $table.passwordPhc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> authSessionsRefs<T extends Object>(
    Expression<T> Function($$AuthSessionsTableAnnotationComposer a) f,
  ) {
    final $$AuthSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.username,
      referencedTable: $db.authSessions,
      getReferencedColumn: (t) => t.username,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AuthSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.authSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({bool authSessionsRefs})
        > {
  $$UsersTableTableManager(_$EvmDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> username = const Value.absent(),
                Value<String> passwordPhc = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                username: username,
                passwordPhc: passwordPhc,
                role: role,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String username,
                required String passwordPhc,
                required String role,
                Value<bool> isActive = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                username: username,
                passwordPhc: passwordPhc,
                role: role,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({authSessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (authSessionsRefs) db.authSessions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (authSessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      User,
                      $UsersTable,
                      AuthSession,
                      $AuthSessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences
                          ._authSessionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$UsersTableReferences(
                        db,
                        table,
                        p0,
                      ).authSessionsRefs,
                      currentColumn: 'username',
                      referencedColumn: 'username',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({bool authSessionsRefs})
    >;
typedef $$AuthSessionsTableCreateCompanionBuilder =
    AuthSessionsCompanion Function({
      required String tokenHash,
      required String username,
      required String createdAt,
      required String expiresAt,
      Value<String?> revokedAt,
      Value<int> rowid,
    });
typedef $$AuthSessionsTableUpdateCompanionBuilder =
    AuthSessionsCompanion Function({
      Value<String> tokenHash,
      Value<String> username,
      Value<String> createdAt,
      Value<String> expiresAt,
      Value<String?> revokedAt,
      Value<int> rowid,
    });

final class $$AuthSessionsTableReferences
    extends BaseReferences<_$EvmDatabase, $AuthSessionsTable, AuthSession> {
  $$AuthSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _usernameTable(_$EvmDatabase db) =>
      db.users.createAlias('auth_sessions__username__users__username');

  $$UsersTableProcessedTableManager get username {
    final $_column = $_itemColumn<String>('username')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.username.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usernameTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AuthSessionsTableFilterComposer
    extends Composer<_$EvmDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get username {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.username,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.username,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuthSessionsTableOrderingComposer
    extends Composer<_$EvmDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get username {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.username,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.username,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuthSessionsTableAnnotationComposer
    extends Composer<_$EvmDatabase, $AuthSessionsTable> {
  $$AuthSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get username {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.username,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.username,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AuthSessionsTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $AuthSessionsTable,
          AuthSession,
          $$AuthSessionsTableFilterComposer,
          $$AuthSessionsTableOrderingComposer,
          $$AuthSessionsTableAnnotationComposer,
          $$AuthSessionsTableCreateCompanionBuilder,
          $$AuthSessionsTableUpdateCompanionBuilder,
          (AuthSession, $$AuthSessionsTableReferences),
          AuthSession,
          PrefetchHooks Function({bool username})
        > {
  $$AuthSessionsTableTableManager(_$EvmDatabase db, $AuthSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tokenHash = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> expiresAt = const Value.absent(),
                Value<String?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuthSessionsCompanion(
                tokenHash: tokenHash,
                username: username,
                createdAt: createdAt,
                expiresAt: expiresAt,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tokenHash,
                required String username,
                required String createdAt,
                required String expiresAt,
                Value<String?> revokedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuthSessionsCompanion.insert(
                tokenHash: tokenHash,
                username: username,
                createdAt: createdAt,
                expiresAt: expiresAt,
                revokedAt: revokedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuthSessionsTable, AuthSession>(table),
                  $$AuthSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({username = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (username) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.username,
                                referencedTable: $$AuthSessionsTableReferences
                                    ._usernameTable(db),
                                referencedColumn: $$AuthSessionsTableReferences
                                    ._usernameTable(db)
                                    .username,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AuthSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $AuthSessionsTable,
      AuthSession,
      $$AuthSessionsTableFilterComposer,
      $$AuthSessionsTableOrderingComposer,
      $$AuthSessionsTableAnnotationComposer,
      $$AuthSessionsTableCreateCompanionBuilder,
      $$AuthSessionsTableUpdateCompanionBuilder,
      (AuthSession, $$AuthSessionsTableReferences),
      AuthSession,
      PrefetchHooks Function({bool username})
    >;
typedef $$BiometricRegistryMetaTableCreateCompanionBuilder =
    BiometricRegistryMetaCompanion Function({
      Value<int> singleton,
      required int revision,
    });
typedef $$BiometricRegistryMetaTableUpdateCompanionBuilder =
    BiometricRegistryMetaCompanion Function({
      Value<int> singleton,
      Value<int> revision,
    });

class $$BiometricRegistryMetaTableFilterComposer
    extends Composer<_$EvmDatabase, $BiometricRegistryMetaTable> {
  $$BiometricRegistryMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BiometricRegistryMetaTableOrderingComposer
    extends Composer<_$EvmDatabase, $BiometricRegistryMetaTable> {
  $$BiometricRegistryMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singleton => $composableBuilder(
    column: $table.singleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BiometricRegistryMetaTableAnnotationComposer
    extends Composer<_$EvmDatabase, $BiometricRegistryMetaTable> {
  $$BiometricRegistryMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singleton =>
      $composableBuilder(column: $table.singleton, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);
}

class $$BiometricRegistryMetaTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $BiometricRegistryMetaTable,
          BiometricRegistryMetaRow,
          $$BiometricRegistryMetaTableFilterComposer,
          $$BiometricRegistryMetaTableOrderingComposer,
          $$BiometricRegistryMetaTableAnnotationComposer,
          $$BiometricRegistryMetaTableCreateCompanionBuilder,
          $$BiometricRegistryMetaTableUpdateCompanionBuilder,
          (
            BiometricRegistryMetaRow,
            BaseReferences<
              _$EvmDatabase,
              $BiometricRegistryMetaTable,
              BiometricRegistryMetaRow
            >,
          ),
          BiometricRegistryMetaRow,
          PrefetchHooks Function()
        > {
  $$BiometricRegistryMetaTableTableManager(
    _$EvmDatabase db,
    $BiometricRegistryMetaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BiometricRegistryMetaTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BiometricRegistryMetaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BiometricRegistryMetaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                Value<int> revision = const Value.absent(),
              }) => BiometricRegistryMetaCompanion(
                singleton: singleton,
                revision: revision,
              ),
          createCompanionCallback:
              ({
                Value<int> singleton = const Value.absent(),
                required int revision,
              }) => BiometricRegistryMetaCompanion.insert(
                singleton: singleton,
                revision: revision,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BiometricRegistryMetaTable,
                    BiometricRegistryMetaRow
                  >(table),
                  BaseReferences<
                    _$EvmDatabase,
                    $BiometricRegistryMetaTable,
                    BiometricRegistryMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BiometricRegistryMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $BiometricRegistryMetaTable,
      BiometricRegistryMetaRow,
      $$BiometricRegistryMetaTableFilterComposer,
      $$BiometricRegistryMetaTableOrderingComposer,
      $$BiometricRegistryMetaTableAnnotationComposer,
      $$BiometricRegistryMetaTableCreateCompanionBuilder,
      $$BiometricRegistryMetaTableUpdateCompanionBuilder,
      (
        BiometricRegistryMetaRow,
        BaseReferences<
          _$EvmDatabase,
          $BiometricRegistryMetaTable,
          BiometricRegistryMetaRow
        >,
      ),
      BiometricRegistryMetaRow,
      PrefetchHooks Function()
    >;
typedef $$StationCyclesTableCreateCompanionBuilder =
    StationCyclesCompanion Function({
      required String stationId,
      required int cycleNo,
      required String openedAt,
      Value<String?> completedAt,
      Value<String?> archivedAt,
      Value<String> status,
      Value<int> registeredCount,
      Value<String> candidateNames,
      Value<int?> resultId,
      Value<int> reuseDelayMinutes,
      Value<Uint8List?> keyEnc,
      Value<int> rowid,
    });
typedef $$StationCyclesTableUpdateCompanionBuilder =
    StationCyclesCompanion Function({
      Value<String> stationId,
      Value<int> cycleNo,
      Value<String> openedAt,
      Value<String?> completedAt,
      Value<String?> archivedAt,
      Value<String> status,
      Value<int> registeredCount,
      Value<String> candidateNames,
      Value<int?> resultId,
      Value<int> reuseDelayMinutes,
      Value<Uint8List?> keyEnc,
      Value<int> rowid,
    });

class $$StationCyclesTableFilterComposer
    extends Composer<_$EvmDatabase, $StationCyclesTable> {
  $$StationCyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StationCyclesTableOrderingComposer
    extends Composer<_$EvmDatabase, $StationCyclesTable> {
  $$StationCyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StationCyclesTableAnnotationComposer
    extends Composer<_$EvmDatabase, $StationCyclesTable> {
  $$StationCyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<int> get cycleNo =>
      $composableBuilder(column: $table.cycleNo, builder: (column) => column);

  GeneratedColumn<String> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<String> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get registeredCount => $composableBuilder(
    column: $table.registeredCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get candidateNames => $composableBuilder(
    column: $table.candidateNames,
    builder: (column) => column,
  );

  GeneratedColumn<int> get resultId =>
      $composableBuilder(column: $table.resultId, builder: (column) => column);

  GeneratedColumn<int> get reuseDelayMinutes => $composableBuilder(
    column: $table.reuseDelayMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get keyEnc =>
      $composableBuilder(column: $table.keyEnc, builder: (column) => column);
}

class $$StationCyclesTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $StationCyclesTable,
          StationCycle,
          $$StationCyclesTableFilterComposer,
          $$StationCyclesTableOrderingComposer,
          $$StationCyclesTableAnnotationComposer,
          $$StationCyclesTableCreateCompanionBuilder,
          $$StationCyclesTableUpdateCompanionBuilder,
          (
            StationCycle,
            BaseReferences<_$EvmDatabase, $StationCyclesTable, StationCycle>,
          ),
          StationCycle,
          PrefetchHooks Function()
        > {
  $$StationCyclesTableTableManager(_$EvmDatabase db, $StationCyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StationCyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StationCyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StationCyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<String> openedAt = const Value.absent(),
                Value<String?> completedAt = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> registeredCount = const Value.absent(),
                Value<String> candidateNames = const Value.absent(),
                Value<int?> resultId = const Value.absent(),
                Value<int> reuseDelayMinutes = const Value.absent(),
                Value<Uint8List?> keyEnc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationCyclesCompanion(
                stationId: stationId,
                cycleNo: cycleNo,
                openedAt: openedAt,
                completedAt: completedAt,
                archivedAt: archivedAt,
                status: status,
                registeredCount: registeredCount,
                candidateNames: candidateNames,
                resultId: resultId,
                reuseDelayMinutes: reuseDelayMinutes,
                keyEnc: keyEnc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required int cycleNo,
                required String openedAt,
                Value<String?> completedAt = const Value.absent(),
                Value<String?> archivedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> registeredCount = const Value.absent(),
                Value<String> candidateNames = const Value.absent(),
                Value<int?> resultId = const Value.absent(),
                Value<int> reuseDelayMinutes = const Value.absent(),
                Value<Uint8List?> keyEnc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StationCyclesCompanion.insert(
                stationId: stationId,
                cycleNo: cycleNo,
                openedAt: openedAt,
                completedAt: completedAt,
                archivedAt: archivedAt,
                status: status,
                registeredCount: registeredCount,
                candidateNames: candidateNames,
                resultId: resultId,
                reuseDelayMinutes: reuseDelayMinutes,
                keyEnc: keyEnc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StationCyclesTable, StationCycle>(table),
                  BaseReferences<
                    _$EvmDatabase,
                    $StationCyclesTable,
                    StationCycle
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StationCyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $StationCyclesTable,
      StationCycle,
      $$StationCyclesTableFilterComposer,
      $$StationCyclesTableOrderingComposer,
      $$StationCyclesTableAnnotationComposer,
      $$StationCyclesTableCreateCompanionBuilder,
      $$StationCyclesTableUpdateCompanionBuilder,
      (
        StationCycle,
        BaseReferences<_$EvmDatabase, $StationCyclesTable, StationCycle>,
      ),
      StationCycle,
      PrefetchHooks Function()
    >;
typedef $$ArchivedVotersTableCreateCompanionBuilder =
    ArchivedVotersCompanion Function({
      required String stationId,
      required int cycleNo,
      required String ref,
      required String name,
      required String voterId,
      Value<String?> dob,
      Value<String?> gender,
      required Uint8List templateEnc,
      required String enrolledAt,
      required String archivedAt,
      Value<int> rowid,
    });
typedef $$ArchivedVotersTableUpdateCompanionBuilder =
    ArchivedVotersCompanion Function({
      Value<String> stationId,
      Value<int> cycleNo,
      Value<String> ref,
      Value<String> name,
      Value<String> voterId,
      Value<String?> dob,
      Value<String?> gender,
      Value<Uint8List> templateEnc,
      Value<String> enrolledAt,
      Value<String> archivedAt,
      Value<int> rowid,
    });

class $$ArchivedVotersTableFilterComposer
    extends Composer<_$EvmDatabase, $ArchivedVotersTable> {
  $$ArchivedVotersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voterId => $composableBuilder(
    column: $table.voterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArchivedVotersTableOrderingComposer
    extends Composer<_$EvmDatabase, $ArchivedVotersTable> {
  $$ArchivedVotersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voterId => $composableBuilder(
    column: $table.voterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dob => $composableBuilder(
    column: $table.dob,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArchivedVotersTableAnnotationComposer
    extends Composer<_$EvmDatabase, $ArchivedVotersTable> {
  $$ArchivedVotersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<int> get cycleNo =>
      $composableBuilder(column: $table.cycleNo, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get voterId =>
      $composableBuilder(column: $table.voterId, builder: (column) => column);

  GeneratedColumn<String> get dob =>
      $composableBuilder(column: $table.dob, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<Uint8List> get templateEnc => $composableBuilder(
    column: $table.templateEnc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enrolledAt => $composableBuilder(
    column: $table.enrolledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );
}

class $$ArchivedVotersTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $ArchivedVotersTable,
          ArchivedVoter,
          $$ArchivedVotersTableFilterComposer,
          $$ArchivedVotersTableOrderingComposer,
          $$ArchivedVotersTableAnnotationComposer,
          $$ArchivedVotersTableCreateCompanionBuilder,
          $$ArchivedVotersTableUpdateCompanionBuilder,
          (
            ArchivedVoter,
            BaseReferences<_$EvmDatabase, $ArchivedVotersTable, ArchivedVoter>,
          ),
          ArchivedVoter,
          PrefetchHooks Function()
        > {
  $$ArchivedVotersTableTableManager(
    _$EvmDatabase db,
    $ArchivedVotersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArchivedVotersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArchivedVotersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArchivedVotersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> voterId = const Value.absent(),
                Value<String?> dob = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<Uint8List> templateEnc = const Value.absent(),
                Value<String> enrolledAt = const Value.absent(),
                Value<String> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchivedVotersCompanion(
                stationId: stationId,
                cycleNo: cycleNo,
                ref: ref,
                name: name,
                voterId: voterId,
                dob: dob,
                gender: gender,
                templateEnc: templateEnc,
                enrolledAt: enrolledAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required int cycleNo,
                required String ref,
                required String name,
                required String voterId,
                Value<String?> dob = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                required Uint8List templateEnc,
                required String enrolledAt,
                required String archivedAt,
                Value<int> rowid = const Value.absent(),
              }) => ArchivedVotersCompanion.insert(
                stationId: stationId,
                cycleNo: cycleNo,
                ref: ref,
                name: name,
                voterId: voterId,
                dob: dob,
                gender: gender,
                templateEnc: templateEnc,
                enrolledAt: enrolledAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArchivedVotersTable, ArchivedVoter>(table),
                  BaseReferences<
                    _$EvmDatabase,
                    $ArchivedVotersTable,
                    ArchivedVoter
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArchivedVotersTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $ArchivedVotersTable,
      ArchivedVoter,
      $$ArchivedVotersTableFilterComposer,
      $$ArchivedVotersTableOrderingComposer,
      $$ArchivedVotersTableAnnotationComposer,
      $$ArchivedVotersTableCreateCompanionBuilder,
      $$ArchivedVotersTableUpdateCompanionBuilder,
      (
        ArchivedVoter,
        BaseReferences<_$EvmDatabase, $ArchivedVotersTable, ArchivedVoter>,
      ),
      ArchivedVoter,
      PrefetchHooks Function()
    >;
typedef $$ArchivedCandidatesTableCreateCompanionBuilder =
    ArchivedCandidatesCompanion Function({
      required String stationId,
      required int cycleNo,
      required int position,
      required String name,
      Value<int> rowid,
    });
typedef $$ArchivedCandidatesTableUpdateCompanionBuilder =
    ArchivedCandidatesCompanion Function({
      Value<String> stationId,
      Value<int> cycleNo,
      Value<int> position,
      Value<String> name,
      Value<int> rowid,
    });

class $$ArchivedCandidatesTableFilterComposer
    extends Composer<_$EvmDatabase, $ArchivedCandidatesTable> {
  $$ArchivedCandidatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArchivedCandidatesTableOrderingComposer
    extends Composer<_$EvmDatabase, $ArchivedCandidatesTable> {
  $$ArchivedCandidatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stationId => $composableBuilder(
    column: $table.stationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cycleNo => $composableBuilder(
    column: $table.cycleNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArchivedCandidatesTableAnnotationComposer
    extends Composer<_$EvmDatabase, $ArchivedCandidatesTable> {
  $$ArchivedCandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stationId =>
      $composableBuilder(column: $table.stationId, builder: (column) => column);

  GeneratedColumn<int> get cycleNo =>
      $composableBuilder(column: $table.cycleNo, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$ArchivedCandidatesTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $ArchivedCandidatesTable,
          ArchivedCandidate,
          $$ArchivedCandidatesTableFilterComposer,
          $$ArchivedCandidatesTableOrderingComposer,
          $$ArchivedCandidatesTableAnnotationComposer,
          $$ArchivedCandidatesTableCreateCompanionBuilder,
          $$ArchivedCandidatesTableUpdateCompanionBuilder,
          (
            ArchivedCandidate,
            BaseReferences<
              _$EvmDatabase,
              $ArchivedCandidatesTable,
              ArchivedCandidate
            >,
          ),
          ArchivedCandidate,
          PrefetchHooks Function()
        > {
  $$ArchivedCandidatesTableTableManager(
    _$EvmDatabase db,
    $ArchivedCandidatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArchivedCandidatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArchivedCandidatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArchivedCandidatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> stationId = const Value.absent(),
                Value<int> cycleNo = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArchivedCandidatesCompanion(
                stationId: stationId,
                cycleNo: cycleNo,
                position: position,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stationId,
                required int cycleNo,
                required int position,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ArchivedCandidatesCompanion.insert(
                stationId: stationId,
                cycleNo: cycleNo,
                position: position,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArchivedCandidatesTable, ArchivedCandidate>(
                    table,
                  ),
                  BaseReferences<
                    _$EvmDatabase,
                    $ArchivedCandidatesTable,
                    ArchivedCandidate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArchivedCandidatesTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $ArchivedCandidatesTable,
      ArchivedCandidate,
      $$ArchivedCandidatesTableFilterComposer,
      $$ArchivedCandidatesTableOrderingComposer,
      $$ArchivedCandidatesTableAnnotationComposer,
      $$ArchivedCandidatesTableCreateCompanionBuilder,
      $$ArchivedCandidatesTableUpdateCompanionBuilder,
      (
        ArchivedCandidate,
        BaseReferences<
          _$EvmDatabase,
          $ArchivedCandidatesTable,
          ArchivedCandidate
        >,
      ),
      ArchivedCandidate,
      PrefetchHooks Function()
    >;
typedef $$PairedDevicesTableCreateCompanionBuilder =
    PairedDevicesCompanion Function({
      required String deviceId,
      required Uint8List keyEnc,
      required String pairedAt,
      required String pairedBy,
      Value<String?> lastSeenAt,
      Value<String?> lastPort,
      Value<bool> isRevoked,
      Value<int> rowid,
    });
typedef $$PairedDevicesTableUpdateCompanionBuilder =
    PairedDevicesCompanion Function({
      Value<String> deviceId,
      Value<Uint8List> keyEnc,
      Value<String> pairedAt,
      Value<String> pairedBy,
      Value<String?> lastSeenAt,
      Value<String?> lastPort,
      Value<bool> isRevoked,
      Value<int> rowid,
    });

class $$PairedDevicesTableFilterComposer
    extends Composer<_$EvmDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedBy => $composableBuilder(
    column: $table.pairedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPort => $composableBuilder(
    column: $table.lastPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRevoked => $composableBuilder(
    column: $table.isRevoked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PairedDevicesTableOrderingComposer
    extends Composer<_$EvmDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get keyEnc => $composableBuilder(
    column: $table.keyEnc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedBy => $composableBuilder(
    column: $table.pairedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPort => $composableBuilder(
    column: $table.lastPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRevoked => $composableBuilder(
    column: $table.isRevoked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PairedDevicesTableAnnotationComposer
    extends Composer<_$EvmDatabase, $PairedDevicesTable> {
  $$PairedDevicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<Uint8List> get keyEnc =>
      $composableBuilder(column: $table.keyEnc, builder: (column) => column);

  GeneratedColumn<String> get pairedAt =>
      $composableBuilder(column: $table.pairedAt, builder: (column) => column);

  GeneratedColumn<String> get pairedBy =>
      $composableBuilder(column: $table.pairedBy, builder: (column) => column);

  GeneratedColumn<String> get lastSeenAt => $composableBuilder(
    column: $table.lastSeenAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPort =>
      $composableBuilder(column: $table.lastPort, builder: (column) => column);

  GeneratedColumn<bool> get isRevoked =>
      $composableBuilder(column: $table.isRevoked, builder: (column) => column);
}

class $$PairedDevicesTableTableManager
    extends
        RootTableManager<
          _$EvmDatabase,
          $PairedDevicesTable,
          PairedDevice,
          $$PairedDevicesTableFilterComposer,
          $$PairedDevicesTableOrderingComposer,
          $$PairedDevicesTableAnnotationComposer,
          $$PairedDevicesTableCreateCompanionBuilder,
          $$PairedDevicesTableUpdateCompanionBuilder,
          (
            PairedDevice,
            BaseReferences<_$EvmDatabase, $PairedDevicesTable, PairedDevice>,
          ),
          PairedDevice,
          PrefetchHooks Function()
        > {
  $$PairedDevicesTableTableManager(_$EvmDatabase db, $PairedDevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PairedDevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PairedDevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PairedDevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<Uint8List> keyEnc = const Value.absent(),
                Value<String> pairedAt = const Value.absent(),
                Value<String> pairedBy = const Value.absent(),
                Value<String?> lastSeenAt = const Value.absent(),
                Value<String?> lastPort = const Value.absent(),
                Value<bool> isRevoked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion(
                deviceId: deviceId,
                keyEnc: keyEnc,
                pairedAt: pairedAt,
                pairedBy: pairedBy,
                lastSeenAt: lastSeenAt,
                lastPort: lastPort,
                isRevoked: isRevoked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required Uint8List keyEnc,
                required String pairedAt,
                required String pairedBy,
                Value<String?> lastSeenAt = const Value.absent(),
                Value<String?> lastPort = const Value.absent(),
                Value<bool> isRevoked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PairedDevicesCompanion.insert(
                deviceId: deviceId,
                keyEnc: keyEnc,
                pairedAt: pairedAt,
                pairedBy: pairedBy,
                lastSeenAt: lastSeenAt,
                lastPort: lastPort,
                isRevoked: isRevoked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PairedDevicesTable, PairedDevice>(table),
                  BaseReferences<
                    _$EvmDatabase,
                    $PairedDevicesTable,
                    PairedDevice
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PairedDevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$EvmDatabase,
      $PairedDevicesTable,
      PairedDevice,
      $$PairedDevicesTableFilterComposer,
      $$PairedDevicesTableOrderingComposer,
      $$PairedDevicesTableAnnotationComposer,
      $$PairedDevicesTableCreateCompanionBuilder,
      $$PairedDevicesTableUpdateCompanionBuilder,
      (
        PairedDevice,
        BaseReferences<_$EvmDatabase, $PairedDevicesTable, PairedDevice>,
      ),
      PairedDevice,
      PrefetchHooks Function()
    >;

class $EvmDatabaseManager {
  final _$EvmDatabase _db;
  $EvmDatabaseManager(this._db);
  $$StationsTableTableManager get stations =>
      $$StationsTableTableManager(_db, _db.stations);
  $$CandidatesTableTableManager get candidates =>
      $$CandidatesTableTableManager(_db, _db.candidates);
  $$VotersTableTableManager get voters =>
      $$VotersTableTableManager(_db, _db.voters);
  $$ResultsTableTableManager get results =>
      $$ResultsTableTableManager(_db, _db.results);
  $$AuditEntriesTableTableManager get auditEntries =>
      $$AuditEntriesTableTableManager(_db, _db.auditEntries);
  $$DeviceLogsTableTableManager get deviceLogs =>
      $$DeviceLogsTableTableManager(_db, _db.deviceLogs);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$AuthSessionsTableTableManager get authSessions =>
      $$AuthSessionsTableTableManager(_db, _db.authSessions);
  $$BiometricRegistryMetaTableTableManager get biometricRegistryMeta =>
      $$BiometricRegistryMetaTableTableManager(_db, _db.biometricRegistryMeta);
  $$StationCyclesTableTableManager get stationCycles =>
      $$StationCyclesTableTableManager(_db, _db.stationCycles);
  $$ArchivedVotersTableTableManager get archivedVoters =>
      $$ArchivedVotersTableTableManager(_db, _db.archivedVoters);
  $$ArchivedCandidatesTableTableManager get archivedCandidates =>
      $$ArchivedCandidatesTableTableManager(_db, _db.archivedCandidates);
  $$PairedDevicesTableTableManager get pairedDevices =>
      $$PairedDevicesTableTableManager(_db, _db.pairedDevices);
}
