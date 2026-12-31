import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syzygy_core_flutter/syzygy_core_flutter.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import 'core/constants/app_constants.dart';
import 'di/app_module.dart';
import 'navigation/app_router.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createRouter();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Feeds Core's tracker, so features can observe it without Flutter.
    final tracker = appContainer.resolve<AppLifecycleTracker>();
    void forward(AppLifecycleState state) => tracker.transition(switch (state) {
      AppLifecycleState.resumed => SyzygyAppLifecycleState.active,
      AppLifecycleState.inactive => SyzygyAppLifecycleState.inactive,
      AppLifecycleState.hidden ||
      AppLifecycleState.paused => SyzygyAppLifecycleState.background,
      AppLifecycleState.detached => SyzygyAppLifecycleState.terminated,
    });
    final current = WidgetsBinding.instance.lifecycleState;
    if (current != null) forward(current);
    _lifecycle = AppLifecycleListener(onStateChange: forward);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
