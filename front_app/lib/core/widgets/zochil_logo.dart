import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// The brand mark: pink ring overlapping yellow U-cup.
class ZochilMark extends StatelessWidget {
  const ZochilMark({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Yellow U-cup (arc open at top)
    final yellowPaint = Paint()
      ..color = ZColors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.15
      ..strokeCap = StrokeCap.round;
    final uRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.425),
      width: w * 0.55,
      height: h * 0.55,
    );
    canvas.drawArc(uRect, 0, 3.14159, false, yellowPaint);

    // Pink ring
    final pinkPaint = Paint()
      ..color = ZColors.pink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.15;
    canvas.drawCircle(Offset(w * 0.5, h * 0.35), w * 0.2375, pinkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Full wordmark: Z[O]CHIL with the brand O-mark replacing the letter O.
class ZochilLogo extends StatelessWidget {
  const ZochilLogo({super.key, this.height = 28, this.light = true});
  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final fg = light ? Colors.white : ZColors.ink;
    final fontSize = height * 0.95;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Z',
          style: GoogleFonts.onest(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: fg,
            letterSpacing: -fontSize * 0.02,
            height: 1,
          ),
        ),
        SizedBox(width: height * 0.04),
        SizedBox(
          width: height * 0.9,
          height: height * 0.9,
          child: CustomPaint(painter: _MarkPainter()),
        ),
        SizedBox(width: height * 0.02),
        Text(
          'CHIL',
          style: GoogleFonts.onest(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: fg,
            letterSpacing: -fontSize * 0.02,
            height: 1,
          ),
        ),
      ],
    );
  }
}
