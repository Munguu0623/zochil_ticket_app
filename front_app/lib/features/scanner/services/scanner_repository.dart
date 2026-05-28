import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

sealed class ScanResult {
  const ScanResult(this.code);
  final String code;
}

class ValidResult extends ScanResult {
  const ValidResult(
    super.code, {
    required this.holderName,
    required this.seat,
    required this.scannedAt,
  });
  final String holderName;
  final String seat;
  final String scannedAt;
}

class UsedResult extends ScanResult {
  const UsedResult(
    super.code, {
    required this.holderName,
    required this.seat,
    required this.firstScannedAt,
    required this.firstScannedBy,
  });
  final String holderName;
  final String seat;
  final String? firstScannedAt;
  final String firstScannedBy;
}

class InvalidResult extends ScanResult {
  const InvalidResult(super.code, {required this.reason});
  final String reason;
}

/// Offline scan — saved to local DB, will sync when connectivity returns.
class PendingResult extends ScanResult {
  const PendingResult(super.code, {this.alreadyQueued = false});

  final bool alreadyQueued;
}

class ScannerRepository {
  ScannerRepository(this._db, this._client);

  final AppDatabase _db;
  final ApiClient _client;

  Future<ScanResult> scan(String code, {required String eventId}) async {
    final scannedAt = DateTime.now().toUtc();

    try {
      final json = await verifyRemote(
        code,
        eventId: eventId,
        scannedAt: scannedAt,
      );
      final status = json['status'] as String;

      await _db.insertScan(
        ScansCompanion.insert(
          ticketCode: code,
          eventId: Value(eventId),
          scannedAt: scannedAt,
          syncedAt: Value(DateTime.now().toUtc()),
          serverStatus: Value(status),
          serverResponse: Value(jsonEncode(json)),
        ),
      );

      return _parseResult(code, json);
    } on ApiException catch (e) {
      if (!e.isRetryable) rethrow;
      // Offline — queue for later sync.
      final existing = await _db.findPendingScan(
        ticketCode: code,
        eventId: eventId,
      );
      if (existing != null) {
        return PendingResult(code, alreadyQueued: true);
      }
      await _db.insertScan(
        ScansCompanion.insert(
          ticketCode: code,
          eventId: Value(eventId),
          scannedAt: scannedAt,
        ),
      );
      return PendingResult(code);
    }
  }

  Future<Map<String, dynamic>> verifyRemote(
    String code, {
    String? eventId,
    required DateTime scannedAt,
  }) {
    return _client.post(
      '/tickets/verify',
      body: {
        'code': code,
        if (eventId != null) 'eventId': eventId,
        'scannedAt': scannedAt.toUtc().toIso8601String(),
      },
    );
  }

  static ScanResult _parseResult(String code, Map<String, dynamic> json) {
    final status = json['status'] as String;
    final ticket = json['ticket'] as Map<String, dynamic>?;
    final holder = ticket?['holderName'] as String? ?? '-';
    final seat = ticket?['seat'] as String? ?? '-';

    return switch (status) {
      'valid' => ValidResult(
        code,
        holderName: holder,
        seat: seat,
        scannedAt: ticket?['scannedAt'] as String? ?? '',
      ),
      'used' => UsedResult(
        code,
        holderName: holder,
        seat: seat,
        firstScannedAt: json['firstScannedAt'] as String?,
        firstScannedBy: json['firstScannedBy'] as String? ?? 'Unknown',
      ),
      _ => InvalidResult(code, reason: json['reason'] as String? ?? status),
    };
  }
}
