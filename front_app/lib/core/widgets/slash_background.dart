import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Decorative diagonal polygon pattern used on the splash and login header.
class SlashBackground extends StatelessWidget {
  const SlashBackground({super.key, this.dark = true, this.child});
  final bool dark;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: dark ? ZColors.purple : Colors.white),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _SlashPainter(
              slash: dark
                  ? Colors.white.withOpacity(0.06)
                  : ZColors.purple.withOpacity(0.05),
            ),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _SlashPainter extends CustomPainter {
  const _SlashPainter({required this.slash});
  final Color slash;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()..color = slash;
    // Lower stripe
    canvas.drawPath(
      Path()
        ..moveTo(0, s.height * 0.616)
        ..lineTo(s.width, s.height * 0.190)
        ..lineTo(s.width, s.height * 0.427)
        ..lineTo(0, s.height * 0.759)
        ..close(),
      paint,
    );
    // Upper stripe
    canvas.drawPath(
      Path()
        ..moveTo(0, s.height * 0.237)
        ..lineTo(s.width * 0.718, 0)
        ..lineTo(s.width, 0)
        ..lineTo(s.width, s.height * 0.095)
        ..lineTo(0, s.height * 0.427)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SlashPainter old) => old.slash != slash;
}
