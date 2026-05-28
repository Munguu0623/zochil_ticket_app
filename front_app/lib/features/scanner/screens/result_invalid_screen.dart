import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/z_pill.dart';
import '../../../core/constants/app_strings.dart';
import '../services/scanner_repository.dart';
import '_result_base.dart';

class ResultInvalidScreen extends StatelessWidget {
  const ResultInvalidScreen({
    super.key,
    required this.result,
    required this.eventName,
  });

  final InvalidResult result;
  final String eventName;

  @override
  Widget build(BuildContext context) {
    return ResultBase(
      tone: ResultTone.red,
      icon: const Icon(Icons.close_rounded, color: Colors.white, size: 56),
      title: S.resultInvalid,
      subtitle: S.resultInvalidSub,
      eventName: eventName,
      ticket: _InvalidTicket(result: result),
      primaryLabel: S.nextScan,
      secondaryLabel: S.reportViolation,
      onPrimary: () => context.pop(),
      onSecondary: () {},
    );
  }
}

class _InvalidTicket extends StatelessWidget {
  const _InvalidTicket({required this.result});
  final InvalidResult result;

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
                color: ZColors.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ZColors.line),
              ),
              child: Center(
                child: Text('?', style: ZText.title(color: ZColors.muteLt)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Танигдаагүй тасалбар', style: ZText.title()),
                  Text('Системд бүртгэлгүй', style: ZText.caption()),
                ],
              ),
            ),
            const ZPill(
              label: 'FAIL',
              tone: ZPillTone.red,
              icon: Icon(Icons.close, color: ZColors.redDk, size: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Reason box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: ZColors.red.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ZColors.red.withOpacity(0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.fieldReason.toUpperCase(),
                style: ZText.labelSm(color: ZColors.redDk),
              ),
              const SizedBox(height: 4),
              Text(
                result.reason,
                style: ZText.body().copyWith(fontSize: 14, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ResultTicketRow(
          label: 'Унших код',
          value: result.code,
          mono: true,
          mute: true,
        ),
        ResultTicketRow(
          label: 'Уншсан',
          value: formatIsoTime(DateTime.now().toUtc().toIso8601String()),
        ),
      ],
    );
  }
}
