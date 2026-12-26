import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/di/app_module.dart';
import 'package:syzygy_base/features/auth/data/auth_session.dart';
import 'package:syzygy_base/features/auth/data/demo_transport.dart';
import 'package:syzygy_base/features/auth/domain/auth_repository.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import 'support/fakes.dart';

void main() {
  late FakeSecureStore store;
  late FakeServer server;

  setUp(() {
    store = FakeSecureStore();
    server = FakeServer();
  });
  tearDown(resetDI);

  Future<void> start([AppConfig? config]) => initDI(
    config: config ?? AppConfig(apiBaseUrl: 'https://api.example.com/'),
    secureStore: store,
    transport: server,
  );

  AuthRepository repository() => appContainer.resolve<AuthRepository>();
  bool signedIn() => appContainer.resolve<AuthSession>().isSignedIn;
  Future<void> login([String password = 'secret']) =>
      repository().login(email: 'user@example.com', password: password);

  Matcher failsWith(AuthFailureReason reason) =>
      throwsA(isA<AuthFailure>().having((e) => e.reason, 'reason', reason));

  test('login posts JSON and stores the session', () async {
    await start();
    await login();
    await pumpEventQueue();

    expect(signedIn(), isTrue);
    expect(store.values['auth.accessToken'], 'access');
    expect(store.values['auth.refreshToken'], 'refresh');
    expect(server.requests.single.url, 'https://api.example.com/auth/login');
  });

  test('wrong password', () async {
    await start();
    await expectLater(
      login('nope'),
      failsWith(AuthFailureReason.wrongCredentials),
    );
    expect(signedIn(), isFalse);
    expect(store.values, isEmpty);
  });

  test('offline and server errors are told apart', () async {
    await start();
    server.offline = true;
    await expectLater(login(), failsWith(AuthFailureReason.offline));
    server
      ..offline = false
      ..failWith = 500;
    await expectLater(login(), failsWith(AuthFailureReason.server));
  });

  test('the session is restored at launch', () async {
    await start();
    await login();
    await resetDI();
    await start();

    expect(signedIn(), isTrue);
  });

  test('a rejected refresh signs out', () async {
    await start();
    await login();
    server.refreshStatus = 400;

    final provider = appContainer.resolve<TokenAuthProvider>();
    await expectLater(provider.refresh(), throwsA(isA<SyzygyError>()));
    await pumpEventQueue();
    await provider.flush();

    expect(signedIn(), isFalse);
    expect(store.values['auth.accessToken'], isNull);
  });

  test('an offline or 5xx refresh keeps the session', () async {
    await start();
    await login();
    final provider = appContainer.resolve<TokenAuthProvider>();

    server.offline = true;
    await expectLater(provider.refresh(), throwsA(isA<SyzygyError>()));
    server
      ..offline = false
      ..refreshStatus = 503;
    await expectLater(provider.refresh(), throwsA(isA<SyzygyError>()));
    await pumpEventQueue();
    await provider.flush();

    expect(signedIn(), isTrue);
    expect(store.values['auth.accessToken'], 'access');
    expect(store.values['auth.refreshToken'], 'refresh');
  });

  test(
    'an expired session with a rejected refresh signs out at launch',
    () async {
      server.expiresIn = -60;
      await start();
      await login();
      await resetDI();
      server.refreshStatus = 401;
      await start();
      await pumpEventQueue();

      expect(signedIn(), isFalse);
    },
  );

  test('an expired session stays signed in while offline', () async {
    server.expiresIn = -60;
    await start();
    await login();
    await resetDI();
    server.offline = true;
    await start();
    await pumpEventQueue();

    expect(signedIn(), isTrue);
  });

  test('logout works offline', () async {
    await start();
    await login();
    server.offline = true;
    await repository().logout();
    await pumpEventQueue();

    expect(signedIn(), isFalse);
    expect(store.values['auth.accessToken'], isNull);
    expect(store.values['auth.refreshToken'], isNull);
  });

  test('logout tells the server', () async {
    await start();
    await login();
    await repository().logout();

    expect(server.paths, '/auth/login /auth/logout');
    expect(server.requests.last.headers['Authorization'], 'Bearer access');
  });

  group('demo mode', () {
    Future<void> demo(String password) =>
        repository().login(email: DemoTransport.email, password: password);

    test('accepts only the demo credentials in debug builds', () async {
      await start(AppConfig());
      await expectLater(
        demo('wrong-password'),
        failsWith(AuthFailureReason.wrongCredentials),
      );
      await demo(DemoTransport.password);
      await pumpEventQueue();

      expect(signedIn(), isTrue);
      expect(store.values['auth.accessToken'], 'demo-access');
      expect(server.requests, isEmpty);
    });

    test('a release build refuses the demo login', () async {
      await start(AppConfig(debugBuild: false));
      await expectLater(
        demo(DemoTransport.password),
        failsWith(AuthFailureReason.notConfigured),
      );
      expect(signedIn(), isFalse);
      expect(store.values, isEmpty);
      expect(server.requests, isEmpty);
    });

    test('a release build refuses a cleartext base URL', () async {
      await start(
        AppConfig(apiBaseUrl: 'http://api.example.com', debugBuild: false),
      );
      await expectLater(login(), failsWith(AuthFailureReason.notConfigured));
      expect(server.requests, isEmpty);
    });
  });
}
