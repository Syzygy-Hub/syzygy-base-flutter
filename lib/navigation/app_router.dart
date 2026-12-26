import 'package:go_router/go_router.dart';

import '../features/auth/data/auth_session.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/settings/settings_screen.dart';

/// Route paths.
abstract final class AppRoutes {
  static const home = '/';
  static const login = '/login';
  static const settings = '/settings';
}

/// The router redirects whenever [session] changes, so screens never navigate
/// on login or logout themselves.
GoRouter createRouter(AuthSession session) => GoRouter(
  initialLocation: AppRoutes.home,
  refreshListenable: session,
  redirect: (context, state) {
    final onLogin = state.matchedLocation == AppRoutes.login;
    if (!session.isSignedIn) return onLogin ? null : AppRoutes.login;
    return onLogin ? AppRoutes.home : null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
      routes: [
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);
