import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../widgets/offline_banner.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    _TabItem(icon: _TabIcon.events, path: '/events'),
    _TabItem(icon: _TabIcon.scanner, path: '/scanner'),
    _TabItem(icon: _TabIcon.history, path: '/history'),
    _TabItem(icon: _TabIcon.profile, path: '/profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    return Scaffold(
      body: AnimatedBuilder(
        animation: AppServices.connectivity,
        builder: (context, _) => Stack(
          children: [
            child,
            if (AppServices.connectivity.isOffline) const OfflineBanner(),
          ],
        ),
      ),
      extendBody: true,
      bottomNavigationBar: _FloatingTabBar(location: location),
    );
  }
}

class _FloatingTabBar extends StatelessWidget {
  const _FloatingTabBar({required this.location});
  final String location;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ZColors.ink,
          borderRadius: BorderRadius.circular(22),
          boxShadow: ZShadows.tabBar,
        ),
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: MainShell._tabs.map((tab) {
              final active = location.startsWith(tab.path);
              return _TabButton(tab: tab, active: active);
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.tab, required this.active});
  final _TabItem tab;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.go(tab.path),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Opacity(opacity: active ? 1.0 : 0.45, child: _buildIcon(tab.icon)),
            if (active)
              Positioned(
                bottom: -6,
                child: Container(
                  width: 18,
                  height: 3,
                  decoration: BoxDecoration(
                    color: ZColors.yellow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(_TabIcon icon) {
    const c = Colors.white;
    const s = 22.0;
    return switch (icon) {
      _TabIcon.events => _SvgIcon.calendar(c, s),
      _TabIcon.scanner => _SvgIcon.qr(c, s),
      _TabIcon.history => _SvgIcon.history(c, s),
      _TabIcon.profile => _SvgIcon.user(c, 20),
    };
  }
}

enum _TabIcon { events, scanner, history, profile }

class _TabItem {
  const _TabItem({required this.icon, required this.path});
  final _TabIcon icon;
  final String path;
}

// Inline SVG icons to avoid asset dependency at scaffold level
abstract final class _SvgIcon {
  static Widget calendar(Color c, double s) =>
      CustomPaint(size: Size(s, s), painter: _CalPainter(c));
  static Widget qr(Color c, double s) =>
      CustomPaint(size: Size(s, s), painter: _QrPainter(c));
  static Widget history(Color c, double s) =>
      CustomPaint(size: Size(s, s), painter: _HistoryPainter(c));
  static Widget user(Color c, double s) =>
      CustomPaint(size: Size(s, s), painter: _UserPainter(c));
}

class _CalPainter extends CustomPainter {
  _CalPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = _stroke(color);
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        s.width * 0.125,
        s.height * 0.208,
        s.width * 0.75,
        s.height * 0.667,
      ),
      const Radius.circular(2),
    );
    c.drawRRect(rr, p);
    c.drawLine(
      Offset(s.width * 0.125, s.height * 0.417),
      Offset(s.width * 0.875, s.height * 0.417),
      p,
    );
    c.drawLine(
      Offset(s.width * 0.333, s.height * 0.125),
      Offset(s.width * 0.333, s.height * 0.292),
      p,
    );
    c.drawLine(
      Offset(s.width * 0.667, s.height * 0.125),
      Offset(s.width * 0.667, s.height * 0.292),
      p,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = _stroke(color);
    // Three small squares
    for (final (x, y) in [(0.125, 0.125), (0.583, 0.125), (0.125, 0.583)]) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            s.width * x,
            s.height * y,
            s.width * 0.292,
            s.height * 0.292,
          ),
          const Radius.circular(1),
        ),
        p,
      );
    }
    // Bottom-right dots
    c.drawRect(
      Rect.fromLTWH(
        s.width * 0.583,
        s.height * 0.583,
        s.width * 0.125,
        s.height * 0.125,
      ),
      Paint()..color = color,
    );
    c.drawRect(
      Rect.fromLTWH(
        s.width * 0.75,
        s.height * 0.583,
        s.width * 0.125,
        s.height * 0.125,
      ),
      Paint()..color = color,
    );
    c.drawRect(
      Rect.fromLTWH(
        s.width * 0.583,
        s.height * 0.75,
        s.width * 0.125,
        s.height * 0.125,
      ),
      Paint()..color = color,
    );
    c.drawRect(
      Rect.fromLTWH(
        s.width * 0.833,
        s.height * 0.583,
        s.width * 0.042,
        s.height * 0.292,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _HistoryPainter extends CustomPainter {
  _HistoryPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = _stroke(color);
    c.drawCircle(Offset(s.width * 0.5, s.height * 0.5), s.width * 0.375, p);
    // Arrow back
    final ap = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(
      Path()
        ..moveTo(s.width * 0.125, s.height * 0.125)
        ..lineTo(s.width * 0.125, s.height * 0.292)
        ..lineTo(s.width * 0.292, s.height * 0.292),
      ap,
    );
    // Clock hands
    c.drawLine(
      Offset(s.width * 0.5, s.height * 0.333),
      Offset(s.width * 0.5, s.height * 0.5),
      p,
    );
    c.drawLine(
      Offset(s.width * 0.5, s.height * 0.5),
      Offset(s.width * 0.625, s.height * 0.583),
      p,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _UserPainter extends CustomPainter {
  _UserPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = _stroke(color);
    c.drawCircle(Offset(s.width * 0.5, s.height * 0.333), s.width * 0.167, p);
    final path = Path()
      ..moveTo(s.width * 0.167, s.height * 0.875)
      ..cubicTo(
        s.width * 0.229,
        s.height * 0.708,
        s.width * 0.354,
        s.height * 0.625,
        s.width * 0.5,
        s.height * 0.625,
      )
      ..cubicTo(
        s.width * 0.646,
        s.height * 0.625,
        s.width * 0.771,
        s.height * 0.708,
        s.width * 0.833,
        s.height * 0.875,
      );
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_) => false;
}

Paint _stroke(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.8
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
