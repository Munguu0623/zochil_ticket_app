import 'dart:convert';
import '../../../core/database/app_database.dart';

enum ScanStatus { valid, used, invalid, pending }

class ScanEntry {
  const ScanEntry({
    required this.id,
    required this.scannedAt,
    required this.time,
    required this.holderName,
    required this.seat,
    required this.code,
    required this.status,
    this.firstScannedAt,
    this.firstScannedBy,
  });

  final String id;
  final DateTime scannedAt;
  final String time;
  final String holderName;
  final String seat;
  final String code;
  final ScanStatus status;
  final String? firstScannedAt; // set on 'used' after sync
  final String? firstScannedBy;

  static ScanEntry fromDb(Scan row) {
    String holderName = '—';
    String seat = '—';
    String? firstScannedAt;
    String? firstScannedBy;

    if (row.serverResponse != null) {
      try {
        final j = jsonDecode(row.serverResponse!) as Map<String, dynamic>;
        final ticket = j['ticket'] as Map<String, dynamic>?;
        holderName = ticket?['holderName'] as String? ?? '—';
        seat = ticket?['seat'] as String? ?? '—';
        firstScannedAt = j['firstScannedAt'] as String?;
        firstScannedBy = j['firstScannedBy'] as String?;
      } catch (_) {}
    }

    return ScanEntry(
      id: 'local-${row.id}',
      scannedAt: row.scannedAt,
      time: _fmt(row.scannedAt),
      holderName: holderName,
      seat: seat,
      code: row.ticketCode,
      status: _toStatus(row.serverStatus, row.syncedAt),
      firstScannedAt: firstScannedAt,
      firstScannedBy: firstScannedBy,
    );
  }

  factory ScanEntry.fromApi(Map<String, dynamic> json) {
    final scannedAt = DateTime.parse(json['scannedAt'] as String);
    return ScanEntry(
      id: json['id'] as String,
      scannedAt: scannedAt,
      time: _fmt(scannedAt),
      holderName: json['holderName'] as String? ?? '-',
      seat: json['seat'] as String? ?? '-',
      code: json['ticketCode'] as String,
      status: _toStatus(json['result'] as String?, scannedAt),
      firstScannedAt: json['firstScannedAt'] as String?,
      firstScannedBy: json['firstScannedBy'] as String?,
    );
  }

  static ScanStatus _toStatus(String? serverStatus, DateTime? syncedAt) {
    if (syncedAt == null) return ScanStatus.pending;
    return switch (serverStatus) {
      'valid' => ScanStatus.valid,
      'used' => ScanStatus.used,
      _ => ScanStatus.invalid,
    };
  }

  static String _fmt(DateTime dt) {
    final l = dt.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:'
        '${l.minute.toString().padLeft(2, '0')}:'
        '${l.second.toString().padLeft(2, '0')}';
  }
}
