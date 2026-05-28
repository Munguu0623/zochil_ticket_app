// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ScansTable extends Scans with TableInfo<$ScansTable, Scan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _ticketCodeMeta = const VerificationMeta(
    'ticketCode',
  );
  @override
  late final GeneratedColumn<String> ticketCode = GeneratedColumn<String>(
    'ticket_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scannedAtMeta = const VerificationMeta(
    'scannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> scannedAt = GeneratedColumn<DateTime>(
    'scanned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverStatusMeta = const VerificationMeta(
    'serverStatus',
  );
  @override
  late final GeneratedColumn<String> serverStatus = GeneratedColumn<String>(
    'server_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverResponseMeta = const VerificationMeta(
    'serverResponse',
  );
  @override
  late final GeneratedColumn<String> serverResponse = GeneratedColumn<String>(
    'server_response',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ticketCode,
    eventId,
    scannedAt,
    syncedAt,
    serverStatus,
    serverResponse,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Scan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ticket_code')) {
      context.handle(
        _ticketCodeMeta,
        ticketCode.isAcceptableOrUnknown(data['ticket_code']!, _ticketCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_ticketCodeMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('scanned_at')) {
      context.handle(
        _scannedAtMeta,
        scannedAt.isAcceptableOrUnknown(data['scanned_at']!, _scannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scannedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('server_status')) {
      context.handle(
        _serverStatusMeta,
        serverStatus.isAcceptableOrUnknown(
          data['server_status']!,
          _serverStatusMeta,
        ),
      );
    }
    if (data.containsKey('server_response')) {
      context.handle(
        _serverResponseMeta,
        serverResponse.isAcceptableOrUnknown(
          data['server_response']!,
          _serverResponseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Scan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Scan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ticketCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ticket_code'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      scannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scanned_at'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      serverStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_status'],
      ),
      serverResponse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_response'],
      ),
    );
  }

  @override
  $ScansTable createAlias(String alias) {
    return $ScansTable(attachedDatabase, alias);
  }
}

class Scan extends DataClass implements Insertable<Scan> {
  final int id;
  final String ticketCode;
  final String? eventId;
  final DateTime scannedAt;
  final DateTime? syncedAt;
  final String? serverStatus;
  final String? serverResponse;
  const Scan({
    required this.id,
    required this.ticketCode,
    this.eventId,
    required this.scannedAt,
    this.syncedAt,
    this.serverStatus,
    this.serverResponse,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ticket_code'] = Variable<String>(ticketCode);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['scanned_at'] = Variable<DateTime>(scannedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    if (!nullToAbsent || serverStatus != null) {
      map['server_status'] = Variable<String>(serverStatus);
    }
    if (!nullToAbsent || serverResponse != null) {
      map['server_response'] = Variable<String>(serverResponse);
    }
    return map;
  }

  ScansCompanion toCompanion(bool nullToAbsent) {
    return ScansCompanion(
      id: Value(id),
      ticketCode: Value(ticketCode),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      scannedAt: Value(scannedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
      serverStatus: serverStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(serverStatus),
      serverResponse: serverResponse == null && nullToAbsent
          ? const Value.absent()
          : Value(serverResponse),
    );
  }

  factory Scan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Scan(
      id: serializer.fromJson<int>(json['id']),
      ticketCode: serializer.fromJson<String>(json['ticketCode']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      scannedAt: serializer.fromJson<DateTime>(json['scannedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
      serverStatus: serializer.fromJson<String?>(json['serverStatus']),
      serverResponse: serializer.fromJson<String?>(json['serverResponse']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ticketCode': serializer.toJson<String>(ticketCode),
      'eventId': serializer.toJson<String?>(eventId),
      'scannedAt': serializer.toJson<DateTime>(scannedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
      'serverStatus': serializer.toJson<String?>(serverStatus),
      'serverResponse': serializer.toJson<String?>(serverResponse),
    };
  }

  Scan copyWith({
    int? id,
    String? ticketCode,
    Value<String?> eventId = const Value.absent(),
    DateTime? scannedAt,
    Value<DateTime?> syncedAt = const Value.absent(),
    Value<String?> serverStatus = const Value.absent(),
    Value<String?> serverResponse = const Value.absent(),
  }) => Scan(
    id: id ?? this.id,
    ticketCode: ticketCode ?? this.ticketCode,
    eventId: eventId.present ? eventId.value : this.eventId,
    scannedAt: scannedAt ?? this.scannedAt,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    serverStatus: serverStatus.present ? serverStatus.value : this.serverStatus,
    serverResponse: serverResponse.present
        ? serverResponse.value
        : this.serverResponse,
  );
  Scan copyWithCompanion(ScansCompanion data) {
    return Scan(
      id: data.id.present ? data.id.value : this.id,
      ticketCode: data.ticketCode.present
          ? data.ticketCode.value
          : this.ticketCode,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      scannedAt: data.scannedAt.present ? data.scannedAt.value : this.scannedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      serverStatus: data.serverStatus.present
          ? data.serverStatus.value
          : this.serverStatus,
      serverResponse: data.serverResponse.present
          ? data.serverResponse.value
          : this.serverResponse,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Scan(')
          ..write('id: $id, ')
          ..write('ticketCode: $ticketCode, ')
          ..write('eventId: $eventId, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('serverStatus: $serverStatus, ')
          ..write('serverResponse: $serverResponse')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ticketCode,
    eventId,
    scannedAt,
    syncedAt,
    serverStatus,
    serverResponse,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Scan &&
          other.id == this.id &&
          other.ticketCode == this.ticketCode &&
          other.eventId == this.eventId &&
          other.scannedAt == this.scannedAt &&
          other.syncedAt == this.syncedAt &&
          other.serverStatus == this.serverStatus &&
          other.serverResponse == this.serverResponse);
}

class ScansCompanion extends UpdateCompanion<Scan> {
  final Value<int> id;
  final Value<String> ticketCode;
  final Value<String?> eventId;
  final Value<DateTime> scannedAt;
  final Value<DateTime?> syncedAt;
  final Value<String?> serverStatus;
  final Value<String?> serverResponse;
  const ScansCompanion({
    this.id = const Value.absent(),
    this.ticketCode = const Value.absent(),
    this.eventId = const Value.absent(),
    this.scannedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.serverStatus = const Value.absent(),
    this.serverResponse = const Value.absent(),
  });
  ScansCompanion.insert({
    this.id = const Value.absent(),
    required String ticketCode,
    this.eventId = const Value.absent(),
    required DateTime scannedAt,
    this.syncedAt = const Value.absent(),
    this.serverStatus = const Value.absent(),
    this.serverResponse = const Value.absent(),
  }) : ticketCode = Value(ticketCode),
       scannedAt = Value(scannedAt);
  static Insertable<Scan> custom({
    Expression<int>? id,
    Expression<String>? ticketCode,
    Expression<String>? eventId,
    Expression<DateTime>? scannedAt,
    Expression<DateTime>? syncedAt,
    Expression<String>? serverStatus,
    Expression<String>? serverResponse,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ticketCode != null) 'ticket_code': ticketCode,
      if (eventId != null) 'event_id': eventId,
      if (scannedAt != null) 'scanned_at': scannedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (serverStatus != null) 'server_status': serverStatus,
      if (serverResponse != null) 'server_response': serverResponse,
    });
  }

  ScansCompanion copyWith({
    Value<int>? id,
    Value<String>? ticketCode,
    Value<String?>? eventId,
    Value<DateTime>? scannedAt,
    Value<DateTime?>? syncedAt,
    Value<String?>? serverStatus,
    Value<String?>? serverResponse,
  }) {
    return ScansCompanion(
      id: id ?? this.id,
      ticketCode: ticketCode ?? this.ticketCode,
      eventId: eventId ?? this.eventId,
      scannedAt: scannedAt ?? this.scannedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      serverStatus: serverStatus ?? this.serverStatus,
      serverResponse: serverResponse ?? this.serverResponse,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ticketCode.present) {
      map['ticket_code'] = Variable<String>(ticketCode.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (scannedAt.present) {
      map['scanned_at'] = Variable<DateTime>(scannedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (serverStatus.present) {
      map['server_status'] = Variable<String>(serverStatus.value);
    }
    if (serverResponse.present) {
      map['server_response'] = Variable<String>(serverResponse.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScansCompanion(')
          ..write('id: $id, ')
          ..write('ticketCode: $ticketCode, ')
          ..write('eventId: $eventId, ')
          ..write('scannedAt: $scannedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('serverStatus: $serverStatus, ')
          ..write('serverResponse: $serverResponse')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ScansTable scans = $ScansTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [scans];
}

typedef $$ScansTableCreateCompanionBuilder =
    ScansCompanion Function({
      Value<int> id,
      required String ticketCode,
      Value<String?> eventId,
      required DateTime scannedAt,
      Value<DateTime?> syncedAt,
      Value<String?> serverStatus,
      Value<String?> serverResponse,
    });
typedef $$ScansTableUpdateCompanionBuilder =
    ScansCompanion Function({
      Value<int> id,
      Value<String> ticketCode,
      Value<String?> eventId,
      Value<DateTime> scannedAt,
      Value<DateTime?> syncedAt,
      Value<String?> serverStatus,
      Value<String?> serverResponse,
    });

class $$ScansTableFilterComposer extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableFilterComposer({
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

  ColumnFilters<String> get ticketCode => $composableBuilder(
    column: $table.ticketCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverStatus => $composableBuilder(
    column: $table.serverStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverResponse => $composableBuilder(
    column: $table.serverResponse,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScansTableOrderingComposer
    extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableOrderingComposer({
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

  ColumnOrderings<String> get ticketCode => $composableBuilder(
    column: $table.ticketCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scannedAt => $composableBuilder(
    column: $table.scannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverStatus => $composableBuilder(
    column: $table.serverStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverResponse => $composableBuilder(
    column: $table.serverResponse,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScansTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ticketCode => $composableBuilder(
    column: $table.ticketCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<DateTime> get scannedAt =>
      $composableBuilder(column: $table.scannedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<String> get serverStatus => $composableBuilder(
    column: $table.serverStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get serverResponse => $composableBuilder(
    column: $table.serverResponse,
    builder: (column) => column,
  );
}

class $$ScansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScansTable,
          Scan,
          $$ScansTableFilterComposer,
          $$ScansTableOrderingComposer,
          $$ScansTableAnnotationComposer,
          $$ScansTableCreateCompanionBuilder,
          $$ScansTableUpdateCompanionBuilder,
          (Scan, BaseReferences<_$AppDatabase, $ScansTable, Scan>),
          Scan,
          PrefetchHooks Function()
        > {
  $$ScansTableTableManager(_$AppDatabase db, $ScansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ticketCode = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<DateTime> scannedAt = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> serverStatus = const Value.absent(),
                Value<String?> serverResponse = const Value.absent(),
              }) => ScansCompanion(
                id: id,
                ticketCode: ticketCode,
                eventId: eventId,
                scannedAt: scannedAt,
                syncedAt: syncedAt,
                serverStatus: serverStatus,
                serverResponse: serverResponse,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ticketCode,
                Value<String?> eventId = const Value.absent(),
                required DateTime scannedAt,
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<String?> serverStatus = const Value.absent(),
                Value<String?> serverResponse = const Value.absent(),
              }) => ScansCompanion.insert(
                id: id,
                ticketCode: ticketCode,
                eventId: eventId,
                scannedAt: scannedAt,
                syncedAt: syncedAt,
                serverStatus: serverStatus,
                serverResponse: serverResponse,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScansTable,
      Scan,
      $$ScansTableFilterComposer,
      $$ScansTableOrderingComposer,
      $$ScansTableAnnotationComposer,
      $$ScansTableCreateCompanionBuilder,
      $$ScansTableUpdateCompanionBuilder,
      (Scan, BaseReferences<_$AppDatabase, $ScansTable, Scan>),
      Scan,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ScansTableTableManager get scans =>
      $$ScansTableTableManager(_db, _db.scans);
}
