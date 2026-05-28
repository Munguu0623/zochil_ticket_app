import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/z_pill.dart';
import '../../../core/constants/app_strings.dart';
import '../services/scanner_repository.dart';
import '_result_base.dart';

class ResultUsedScreen extends StatelessWidget {
  const ResultUsedScreen({
    super.key,
    required this.result,
    required this.eventName,
  });

  final UsedResult result;
  final String eventName;

  @override
  Widget build(BuildContext context) {
    return ResultBase(
      tone: ResultTone.amber,
      icon: const Icon(
        Icons.access_time_rounded,
        color: Color(0xFF3D2603),
        size: 56,
      ),
      title: S.resultUsed,
      subtitle: S.resultUsedSub,
      eventName: eventName,
      ticket: _UsedTicket(result: result),
      primaryLabel: S.nextScan,
      secondaryLabel: S.seeDetail,
      onPrimary: () => context.pop(),
      onSecondary: () {},
    );
  }
}

class _UsedTicket extends StatelessWidget {
  const _UsedTicket({required this.result});
  final UsedResult result;

  String get _firstScanDisplay {
    final iso = result.firstScannedAt;
    if (iso == null || iso.isEmpty) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      final time = '${_pad(dt.hour)}:${_pad(dt.minute)}:${_pad(dt.second)}';
      return '$time · ${_formatAgo(diff)}';
    } catch (_) {
      return iso;
    }
  }

  String _formatAgo(Duration d) {
    if (d.inMinutes < 60) return '${d.inMinutes} минут өмнө';
    if (d.inHours < 24) return '${d.inHours} цаг өмнө';
    return '${d.inDays} өдрийн өмнө';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6B5BFF), Color(0xFFB26BFF)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  resolveInitials(result.holderName),
                  style: ZText.title(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(result.holderName, style: ZText.title()),
                  Text(S.resultUsed, style: ZText.caption()),
                ],
              ),
            ),
            const ZPill(
              label: 'USED',
              tone: ZPillTone.amber,
              icon: Icon(Icons.access_time, color: Color(0xFFA86200), size: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // First-scan alert box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ZColors.amber.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ZColors.amber.withOpacity(0.20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Color(0xFFA86200),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    S.fieldFirstScan.toUpperCase(),
                    style: ZText.labelSm(color: const Color(0xFFA86200)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_firstScanDisplay, style: ZText.bodySemibold()),
              const SizedBox(height: 2),
              Text(
                'тасалбар шалгагч: ${result.firstScannedBy}',
                style: ZText.caption(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ResultTicketRow(
          label: S.fieldSector,
          value: result.seat.isEmpty ? '—' : result.seat,
        ),
        ResultTicketRow(label: S.fieldCode, value: result.code, mono: true),
      ],
    );
  }
}
