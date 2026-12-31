import 'package:go_router/go_router.dart';

import '../features/start/start_screen.dart';

/// Route paths.
abstract final class AppRoutes {
  static const start = '/';
}

/// The navigation shell. Add your screens to [routes].
GoRouter createRouter() => GoRouter(
  initialLocation: AppRoutes.start,
  routes: [
    GoRoute(
      path: AppRoutes.start,
      builder: (context, state) => const StartScreen(),
    ),
  ],
);
