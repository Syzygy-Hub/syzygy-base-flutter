import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/app.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/di/app_module.dart';
import 'package:syzygy_base/features/auth/data/demo_transport.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import 'support/fakes.dart';

void main() {
  tearDown(resetDI);

  testWidgets('demo login, settings and sign out', (tester) async {
    await initDI(config: AppConfig(), secureStore: FakeSecureStore());
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(find.text('Demo mode'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, DemoTransport.email);
    await tester.enterText(fields.last, 'wrong');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);

    await tester.enterText(fields.last, DemoTransport.password);
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.text('Welcome!'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DestructiveButton));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('follows the system dark setting', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await initDI(config: AppConfig(), secureStore: FakeSecureStore());
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Welcome back'));
    expect(SyzygyThemeProvider.of(context), SyzygyTheme.dark);
  });
}
