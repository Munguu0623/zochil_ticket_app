import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/z_pill.dart';
import '../../../core/constants/app_strings.dart';
import '../services/scanner_repository.dart';
import '_result_base.dart';

class ResultValidScreen extends StatelessWidget {
  const ResultValidScreen({
    super.key,
    required this.result,
    required this.eventName,
  });

  final ValidResult result;
  final String eventName;

  @override
  Widget build(BuildContext context) {
    return ResultBase(
      tone: ResultTone.green,
      icon: const Icon(Icons.check_rounded, color: Colors.white, size: 56),
      title: S.resultValid,
      subtitle: S.resultValidSub,
      eventName: eventName,
      ticket: _ValidTicket(result: result),
      primaryLabel: S.nextScan,
      secondaryLabel: S.seeDetail,
      onPrimary: () => context.pop(),
      onSecondary: () {},
    );
  }
}

class _ValidTicket extends StatelessWidget {
  const _ValidTicket({required this.result});
  final ValidResult result;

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
                  colors: [ZColors.purple, ZColors.pink],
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
                  Text(S.resultValid, style: ZText.caption()),
                ],
              ),
            ),
            const ZPill(
              label: 'VALID',
              tone: ZPillTone.green,
              icon: Icon(Icons.check, color: ZColors.greenDk, size: 14),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ResultTicketRow(
          label: S.fieldSector,
          value: result.seat.isEmpty ? '—' : result.seat,
        ),
        ResultTicketRow(label: S.fieldCode, value: result.code, mono: true),
        ResultTicketRow(
          label: S.fieldChecked,
          value: formatIsoTime(result.scannedAt),
        ),
      ],
    );
  }
}
