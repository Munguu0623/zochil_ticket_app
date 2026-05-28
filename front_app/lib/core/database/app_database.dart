import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

part 'app_database.g.dart';

// Offline-first scan queue.
// syncedAt IS NULL → pending upload; non-null → already synced.
class Scans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get ticketCode => text()();
  TextColumn get eventId => text().nullable()();
  DateTimeColumn get scannedAt => dateTime()(); // local device time of scan
  DateTimeColumn get syncedAt => dateTime().nullable()();
  TextColumn get serverStatus =>
      text().nullable()(); // valid/used/invalid/expired
  TextColumn get serverResponse => text().nullable()(); // raw JSON from server
}

@DriftDatabase(tables: [Scans])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(
    name: 'zochil_scans',
    web: kIsWeb
        ? DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          )
        : null,
  ));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(scans, scans.eventId);
      }
    },
  );

  Stream<List<Scan>> watchRecentScans() =>
      (select(scans)..orderBy([(t) => OrderingTerm.desc(t.scannedAt)])).watch();

  Stream<List<Scan>> watchPendingScans() =>
      (select(scans)
            ..where((t) => t.syncedAt.isNull())
            ..orderBy([(t) => OrderingTerm.desc(t.scannedAt)]))
          .watch();

  Future<List<Scan>> getPendingScans() =>
      (select(scans)..where((t) => t.syncedAt.isNull())).get();

  Future<Scan?> findPendingScan({
    required String ticketCode,
    required String? eventId,
  }) {
    final query = select(scans)
      ..where((t) {
        final sameEvent = eventId == null
            ? t.eventId.isNull()
            : t.eventId.equals(eventId);
        return t.ticketCode.equals(ticketCode) &
            t.syncedAt.isNull() &
            sameEvent;
      });
    return query.getSingleOrNull();
  }

  Future<int> insertScan(ScansCompanion entry) => into(scans).insert(entry);

  Future<void> markSynced(
    int id, {
    required String status,
    required String? responseJson,
  }) => (update(scans)..where((t) => t.id.equals(id))).write(
    ScansCompanion(
      syncedAt: Value(DateTime.now().toUtc()),
      serverStatus: Value(status),
      serverResponse: Value(responseJson),
    ),
  );
}
