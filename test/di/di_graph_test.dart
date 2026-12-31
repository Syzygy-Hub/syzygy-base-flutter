import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_ai_flutter/syzygy_ai_flutter.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/di/app_module.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import '../support/fakes.dart';

void main() {
  tearDown(resetDI);

  Future<void> init([String apiBaseUrl = '']) => initDI(
    config: AppConfig(apiBaseUrl: apiBaseUrl),
    secureStore: FakeSecureStore(),
    transport: RecordingTransport(),
  );

  test('every registered type resolves', () async {
    await init();

    expect(registeredResolvers, hasLength(19));
    for (final resolve in registeredResolvers) {
      expect(resolve, returnsNormally);
    }
  });

  test('concurrent initialisation registers once', () async {
    final first = init();
    final second = init();

    expect(identical(first, second), isTrue);
    await first;
  });

  test('token refresh is off without a base URL', () async {
    await init();

    expect(appContainer.resolve<TokenAuthProvider>().refreshConfig, isNull);
  });

  test('token refresh uses the base URL', () async {
    await init('https://api.example.com/');

    expect(
      appContainer.resolve<TokenAuthProvider>().refreshConfig?.endpoint,
      'https://api.example.com/auth/refresh',
    );
  });

  test('token refresh is off over http, to localhost too', () async {
    await init('http://localhost:8080');
    final auth = appContainer.resolve<TokenAuthProvider>();
    auth.authenticate(
      const AuthToken(accessToken: 'access', refreshToken: 'refresh'),
    );

    await expectLater(
      auth.refresh(),
      throwsA(isA<TokenRefreshNotConfiguredError>()),
    );
    expect(auth.state, isA<Authenticated>());
  });

  test('the connectivity detector reports to the contract', () async {
    await init();
    final connectivity = appContainer.resolve<ConnectivityProvider>();
    expect(connectivity.state, ConnectivityState.unknown);

    appContainer.resolve<ReportedConnectivityProvider>().report(
      ConnectivityState.disconnected,
    );
    expect(connectivity.state, ConnectivityState.disconnected);
  });

  test('AI is the fake provider with in-memory memory', () async {
    await init();

    expect(appContainer.resolve<LLMProvider>(), isA<FakeLLMProvider>());
    expect(
      appContainer.resolve<NamespacedMemoryManager>(),
      isA<InMemoryMemoryManager>(),
    );
  });
}
