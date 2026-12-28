import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/app.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/core/constants/app_constants.dart';
import 'package:syzygy_base/di/app_module.dart';
import 'package:syzygy_core_flutter/syzygy_core_flutter.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import 'support/fakes.dart';

void main() {
  late RecordingTransport transport;

  Future<void> start(WidgetTester tester) async {
    transport = RecordingTransport();
    await initDI(
      config: AppConfig(),
      secureStore: FakeSecureStore(),
      transport: transport,
    );
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
  }

  tearDown(resetDI);

  testWidgets('launches to the app name and sends nothing', (tester) async {
    await start(tester);

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is ButtonStyleButton), findsNothing);
    expect(transport.requests, isEmpty);
  });

  testWidgets('follows the system dark setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await start(tester);

    final context = tester.element(find.text(AppConstants.appName));
    expect(SyzygyThemeProvider.of(context), SyzygyTheme.dark);
  });

  testWidgets('forwards the app lifecycle to Core', (tester) async {
    await start(tester);
    final tracker = appContainer.resolve<AppLifecycleTracker>();

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(tracker.currentState, SyzygyAppLifecycleState.background);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(tracker.currentState, SyzygyAppLifecycleState.active);
  });
}
