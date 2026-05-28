import 'package:go_router/go_router.dart';
import '../state/auth_notifier.dart';
import '../shell/main_shell.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/events/models/event.dart';
import '../../features/events/screens/events_screen.dart';
import '../../features/scanner/models/scan_payload.dart';
import '../../features/scanner/services/scanner_repository.dart';
import '../../features/scanner/screens/scanner_screen.dart';
import '../../features/scanner/screens/result_valid_screen.dart';
import '../../features/scanner/screens/result_used_screen.dart';
import '../../features/scanner/screens/result_invalid_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

GoRouter buildAppRouter(AuthNotifier auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      // Splash screen handles its own navigation — don't intercept it.
      if (loc == '/') return null;
      if (!auth.isLoggedIn && loc != '/login') return '/login';
      if (auth.isLoggedIn && loc == '/login') return '/events';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/scanner',
        redirect: (_, state) => state.extra == null ? '/events' : null,
        builder: (_, state) => ScannerScreen(event: state.extra! as Event),
      ),
      GoRoute(
        path: '/scanner/valid',
        redirect: (_, state) => state.extra == null ? '/events' : null,
        builder: (_, state) {
          final p = state.extra! as ScanPayload;
          return ResultValidScreen(
            result: p.result as ValidResult,
            eventName: p.eventName,
          );
        },
      ),
      GoRoute(
        path: '/scanner/used',
        redirect: (_, state) => state.extra == null ? '/events' : null,
        builder: (_, state) {
          final p = state.extra! as ScanPayload;
          return ResultUsedScreen(
            result: p.result as UsedResult,
            eventName: p.eventName,
          );
        },
      ),
      GoRoute(
        path: '/scanner/invalid',
        redirect: (_, state) => state.extra == null ? '/events' : null,
        builder: (_, state) {
          final p = state.extra! as ScanPayload;
          return ResultInvalidScreen(
            result: p.result as InvalidResult,
            eventName: p.eventName,
          );
        },
      ),
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/events', builder: (_, __) => const EventsScreen()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),
    ],
  );
}
