import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum ZPillTone { purple, green, amber, red, pink, ink, white }

class ZPill extends StatelessWidget {
  const ZPill({
    super.key,
    required this.label,
    this.tone = ZPillTone.purple,
    this.icon,
  });

  final String label;
  final ZPillTone tone;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _palette(tone);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 6)],
            Text(label, style: ZText.pill(color: fg)),
          ],
        ),
      ),
    );
  }

  static (Color, Color) _palette(ZPillTone tone) => switch (tone) {
    ZPillTone.purple => (ZColors.purple.withOpacity(0.10), ZColors.purple),
    ZPillTone.green => (ZColors.green.withOpacity(0.12), ZColors.greenDk),
    ZPillTone.amber => (
      ZColors.amber.withOpacity(0.14),
      const Color(0xFFA86200),
    ),
    ZPillTone.red => (ZColors.red.withOpacity(0.12), ZColors.redDk),
    ZPillTone.pink => (ZColors.pink.withOpacity(0.10), ZColors.pink),
    ZPillTone.ink => (ZColors.ink.withOpacity(0.06), ZColors.ink),
    ZPillTone.white => (Colors.white.withOpacity(0.18), Colors.white),
  };
}
