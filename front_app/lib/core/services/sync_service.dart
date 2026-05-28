import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../network/api_exception.dart';
import 'connectivity_notifier.dart';
import '../../features/scanner/services/scanner_repository.dart';

class SyncService {
  SyncService(this._db, this._scannerRepository, this._connectivity);

  final AppDatabase _db;
  final ScannerRepository _scannerRepository;
  final ConnectivityNotifier _connectivity;
  Timer? _timer;
  VoidCallback? _connectivityListener;
  bool _isFlushing = false;

  /// Call once after login. Retries every 30 s until stopped.
  void start() {
    if (_connectivityListener == null) {
      _connectivityListener = () {
        if (!_connectivity.isOffline) _flush();
      };
      _connectivity.addListener(_connectivityListener!);
    }
    _flush();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _flush());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    final listener = _connectivityListener;
    if (listener != null) {
      _connectivity.removeListener(listener);
      _connectivityListener = null;
    }
  }

  /// Manually trigger a sync (e.g. when connectivity is restored).
  Future<void> flush() => _flush();

  Future<void> _flush() async {
    if (_isFlushing) return;
    _isFlushing = true;

    try {
      final pending = await _db.getPendingScans();
      if (pending.isEmpty) return;

      for (final scan in pending) {
        try {
          final result = await _scannerRepository.verifyRemote(
            scan.ticketCode,
            eventId: scan.eventId,
            scannedAt: scan.scannedAt,
          );
          await _db.markSynced(
            scan.id,
            status: result['status'] as String,
            responseJson: jsonEncode(result),
          );
        } on ApiException catch (e) {
          if (e.isUnauthorized) {
            stop();
            return;
          }
          // Network still unavailable; retry on the next tick.
        } on Exception {
          // Network still unavailable; retry on the next tick.
        }
      }
    } finally {
      _isFlushing = false;
    }
  }
}
