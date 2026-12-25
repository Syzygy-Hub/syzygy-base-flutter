import 'package:flutter/foundation.dart';
import 'package:syzygy_core_flutter/syzygy_core_flutter.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart'
    show StorageProvider;
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import '../config/app_config.dart';
import '../core/crash_reporting.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/auth_session.dart';
import '../features/auth/data/demo_transport.dart';
import '../features/auth/data/secure_store.dart';
import '../features/auth/domain/auth_repository.dart';

SyzygyContainer _container = SyzygyContainer();

/// The app-wide DI container.
SyzygyContainer get appContainer => _container;

/// One resolver per registration, in registration order, so tests can check
/// that everything resolves.
final List<Object Function()> registeredResolvers = [];

Future<void>? _initialization;

/// Registers every dependency, then restores the saved session. Await it before
/// showing the first screen. Later calls return the same future.
///
/// The arguments replace the platform defaults in tests.
Future<void> initDI({
  AppConfig? config,
  SecureStoreAdapter? secureStore,
  HttpTransport? transport,
}) => _initialization ??= _init(config, secureStore, transport);

Future<void> _init(
  AppConfig? config,
  SecureStoreAdapter? secureStore,
  HttpTransport? transport,
) async {
  final appConfig = config ?? AppConfig.fromEnvironment();
  // The literal kDebugMode lets release builds drop the demo code.
  final demo = kDebugMode && appConfig.isDemo;
  final baseUrl = demo ? DemoTransport.baseUrl : appConfig.apiBaseUrl;

  void register<T extends Object>(T Function(SyzygyContainer) factory) {
    _container.register<T>(Lifetime.singleton, factory);
    registeredResolvers.add(() => _container.resolve<T>());
  }

  register<AppConfig>((_) => appConfig);
  register<Logger>((_) {
    final logger = Logger();
    // Release builds log nothing.
    if (kDebugMode) logger.addDestination(ConsoleLogDestination());
    return logger;
  });
  register<CrashReporter>((_) => const NoOpCrashReporter());
  register<EventBus>((_) => EventBus());
  register<ConfigRegistry>((_) => ConfigRegistry());
  register<InMemoryFeatureFlagProvider>((_) => InMemoryFeatureFlagProvider());
  register<DefaultScheduler>((_) => DefaultScheduler());
  register<AppLifecycleTracker>((_) => AppLifecycleTracker());
  register<SecureStoreAdapter>(
    (_) =>
        secureStore ??
        FlutterSecureStoreAdapter(keyPrefix: demo ? 'demo.' : ''),
  );
  register<StorageProvider>(
    (c) => SecureStorageProvider(
      adapter: c.resolve<SecureStoreAdapter>(),
      logger: c.resolve<Logger>(),
    ),
  );
  register<HttpNetworkClient>(
    (c) => HttpNetworkClient(
      transport: demo ? DemoTransport() : transport,
      logger: c.resolve<Logger>(),
    ),
  );
  register<TokenAuthProvider>(
    (c) => TokenAuthProvider(
      storage: c.resolve<StorageProvider>(),
      refreshClient: c.resolve<HttpNetworkClient>(),
      refreshConfig: demo || appConfig.hasUsableBaseUrl
          ? TokenRefreshConfig(endpoint: '$baseUrl/auth/refresh')
          : null,
      logger: c.resolve<Logger>(),
    ),
  );
  // Use this client for API calls that need the signed-in user.
  register<AuthenticatedNetworkClient>((c) {
    final host = Uri.tryParse(baseUrl)?.host ?? '';
    return AuthenticatedNetworkClient(
      c.resolve<HttpNetworkClient>(),
      c.resolve<TokenAuthProvider>(),
      [if (host.isNotEmpty) host],
    );
  });
  register<AuthRepository>(
    (c) => AuthRepositoryImpl(
      config: appConfig,
      baseUrl: baseUrl,
      client: c.resolve<HttpNetworkClient>(),
      authProvider: c.resolve<TokenAuthProvider>(),
    ),
  );
  register<AuthSession>((c) => AuthSession(c.resolve<TokenAuthProvider>()));

  await appContainer.resolve<AuthSession>().restore();
}

/// Disposes everything registered so that [initDI] starts clean. For tests.
Future<void> resetDI() async {
  if (_initialization != null) {
    appContainer.resolve<AuthSession>().dispose();
    appContainer.resolve<TokenAuthProvider>().dispose();
    appContainer.resolve<HttpNetworkClient>().dispose();
  }
  _container.dispose();
  _container = SyzygyContainer();
  registeredResolvers.clear();
  _initialization = null;
}
