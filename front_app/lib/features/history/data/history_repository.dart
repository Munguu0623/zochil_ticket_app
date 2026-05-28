import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../models/scan_entry.dart';

class HistoryRepository {
  const HistoryRepository(this._client, this._db);

  final ApiClient _client;
  final AppDatabase _db;

  Future<List<ScanEntry>> listRemoteHistory() async {
    final json = await _client.get('/tickets/history');
    final scansJson = json['scans'];

    if (scansJson is! List) {
      throw const FormatException('Expected scan history list response');
    }

    return scansJson
        .map((scan) => ScanEntry.fromApi(scan as Map<String, dynamic>))
        .toList(growable: false);
  }

  Stream<List<ScanEntry>> watchPendingScans() {
    return _db.watchPendingScans().map(
      (rows) => rows.map(ScanEntry.fromDb).toList(growable: false),
    );
  }
}
