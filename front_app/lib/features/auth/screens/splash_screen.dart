import 'dart:math' show pi;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/slash_background.dart';
import '../../../core/widgets/zochil_logo.dart';
import '../../../core/constants/app_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      context.go(AppServices.auth.isLoggedIn ? '/events' : '/login');
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SlashBackground(
        child: Stack(
          children: [
            // Logo + tagline centered
            Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ZochilLogo(height: 42, light: true),
                    const SizedBox(height: 28),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Text(
                          S.appTagline.toUpperCase(),
                          style: ZText.label(
                            color: Colors.white,
                          ).copyWith(letterSpacing: 1.4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Spinner
            Positioned(
              bottom: 110,
              left: 0,
              right: 0,
              child: Center(
                child: RotationTransition(
                  turns: _spin,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: CustomPaint(painter: _SpinnerPainter()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 3.0;
    final r = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.height / 2);

    // Background ring
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.16),
    );

    // Yellow arc (top half: -90° to 0°)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      -pi / 2,
      pi / 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = ZColors.yellow,
    );

    // Pink arc (right half: 0° to 90°)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r),
      0,
      pi / 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt
        ..color = ZColors.pink,
    );
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter old) => false;
}
