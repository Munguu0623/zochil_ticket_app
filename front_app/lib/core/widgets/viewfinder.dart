import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Animated QR scanner viewfinder with corner brackets and scan line.
class Viewfinder extends StatefulWidget {
  const Viewfinder({
    super.key,
    this.size = 244,
    this.color = Colors.white,
    this.cornerSize = 36,
    this.showScanLine = true,
  });

  final double size;
  final Color color;
  final double cornerSize;
  final bool showScanLine;

  @override
  State<Viewfinder> createState() => _ViewfinderState();
}

class _ViewfinderState extends State<Viewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _line;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _line = Tween<double>(
      begin: 0.08,
      end: 0.88,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          // Corner brackets
          CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _CornerPainter(
              color: widget.color,
              cornerSize: widget.cornerSize,
              strokeWidth: 4,
            ),
          ),
          // Scan line + gradient sweep
          if (widget.showScanLine)
            AnimatedBuilder(
              animation: _line,
              builder: (_, __) {
                final lineY = widget.size * _line.value;
                return Stack(
                  children: [
                    // glow gradient from top to scan line
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 0,
                      height: lineY,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              ZColors.yellow.withOpacity(0.13),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // scan line bar
                    Positioned(
                      left: 12,
                      right: 12,
                      top: lineY,
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Colors.transparent,
                              ZColors.yellow,
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: ZColors.yellow.withOpacity(0.7),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          // Brand accent dots
          Positioned(top: -10, left: -10, child: _Dot(color: ZColors.pink)),
          Positioned(
            bottom: -10,
            right: -10,
            child: _Dot(color: ZColors.yellow),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter({
    required this.color,
    required this.cornerSize,
    required this.strokeWidth,
  });

  final Color color;
  final double cornerSize;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final r = 18.0;
    final c = cornerSize;
    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, c)
        ..lineTo(0, r)
        ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
        ..lineTo(c, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - c, 0)
        ..lineTo(w - r, 0)
        ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
        ..lineTo(w, c),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, h - c)
        ..lineTo(0, h - r)
        ..arcToPoint(Offset(r, h), radius: Radius.circular(r), clockwise: false)
        ..lineTo(c, h),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - c, h)
        ..lineTo(w - r, h)
        ..arcToPoint(
          Offset(w, h - r),
          radius: Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(w, h - c),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) =>
      old.color != color || old.cornerSize != cornerSize;
}
