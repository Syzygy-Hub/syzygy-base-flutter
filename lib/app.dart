import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import 'core/constants/app_constants.dart';
import 'di/app_module.dart';
import 'features/auth/data/auth_session.dart';
import 'navigation/app_router.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createRouter(
    appContainer.resolve<AuthSession>(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: SyzygyTheme.defaultTheme.toThemeData(),
      darkTheme: SyzygyTheme.dark.toThemeData(),
      routerConfig: _router,
      // Follows the system light/dark and high-contrast settings.
      builder: (context, child) => SyzygyThemeProvider(child: child!),
    );
  }
}
