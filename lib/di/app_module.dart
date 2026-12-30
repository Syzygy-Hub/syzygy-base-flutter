import 'package:flutter/foundation.dart';
import 'package:syzygy_ai_flutter/syzygy_ai_flutter.dart';
import 'package:syzygy_core_flutter/syzygy_core_flutter.dart';
import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart'
    show AnalyticsProvider, ConnectivityProvider, StorageProvider;
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import '../config/app_config.dart';
import '../core/crash_reporting.dart';
import '../core/log_analytics.dart';
import '../core/secure_store.dart';

SyzygyContainer _container = SyzygyContainer();

/// The app-wide DI container.
SyzygyContainer get appContainer => _container;

/// One resolver per registration, in registration order, so tests can check
/// that everything resolves.
final List<Object Function()> registeredResolvers = [];

Future<void>? _initialization;

/// Registers every dependency, then restores any saved token. Await it before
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

  void register<T extends Object>(T Function(SyzygyContainer) factory) {
    _container.register<T>(Lifetime.singleton, factory);
    registeredResolvers.add(() => _container.resolve<T>());
  }

  // Logging, configuration and crash reporting.
  register<Logger>((_) {
    final logger = Logger();
    // Release builds log nothing.
    if (kDebugMode) logger.addDestination(ConsoleLogDestination());
    return logger;
  });
  register<AppConfig>((_) => appConfig);
  register<CrashReporter>((_) => const NoOpCrashReporter());

  // Services.
  register<SecureStoreAdapter>(
    (_) => secureStore ?? const FlutterSecureStoreAdapter(),
  );
  register<StorageProvider>(
    (c) => SecureStorageProvider(
      adapter: c.resolve<SecureStoreAdapter>(),
      logger: c.resolve<Logger>(),
    ),
  );
  register<HttpNetworkClient>(
    (c) => HttpNetworkClient(transport: transport, logger: c.resolve<Logger>()),
  );
  register<TokenAuthProvider>(
    (c) => TokenAuthProvider(
      storage: c.resolve<StorageProvider>(),
      refreshClient: c.resolve<HttpNetworkClient>(),
      // Debug builds may use http, which must never carry the refresh token.
      refreshConfig: appConfig.hasSecureBaseUrl
          ? TokenRefreshConfig(endpoint: '${appConfig.apiBaseUrl}/auth/refresh')
          : null,
      logger: c.resolve<Logger>(),
    ),
  );
  // Use this client for API calls that need the signed-in user.
  register<AuthenticatedNetworkClient>((c) {
    final host = Uri.tryParse(appConfig.apiBaseUrl)?.host ?? '';
    return AuthenticatedNetworkClient(
      c.resolve<HttpNetworkClient>(),
      c.resolve<TokenAuthProvider>(),
      [if (host.isNotEmpty) host],
    );
  });
  // Stays `unknown` until the app's own detector calls `report`.
  register<ReportedConnectivityProvider>((_) => ReportedConnectivityProvider());
  register<ConnectivityProvider>(
    (c) => c.resolve<ReportedConnectivityProvider>(),
  );
  register<AnalyticsProvider>((c) => LogAnalyticsProvider(c.resolve<Logger>()));

  // Core.
  register<EventBus>(
    (c) => EventBus(
      onHandlerError: (error, event) =>
          c.resolve<Logger>().error('Event handler failed', error: error),
    ),
  );
  register<ConfigRegistry>(
    (_) => ConfigRegistry(
      environment:
          appConfig.isDebugBuild && appConfig.environment == AppEnvironment.dev
          ? SyzygyEnvironment.debug
          : SyzygyEnvironment.production,
    ),
  );
  register<InMemoryFeatureFlagProvider>((_) => InMemoryFeatureFlagProvider());
  register<DefaultScheduler>((_) => DefaultScheduler());
  register<AppLifecycleTracker>((_) => AppLifecycleTracker());
  register<SyzygyRouter>((_) => SyzygyRouter());

  // AI: a fake provider that needs no key and sends nothing.
  register<LLMProvider>((_) => const FakeLLMProvider());
  register<NamespacedMemoryManager>((_) => InMemoryMemoryManager());

  await appContainer.resolve<TokenAuthProvider>().restore();
}

/// Disposes everything registered so that [initDI] starts clean. For tests.
Future<void> resetDI() async {
  if (_initialization != null) {
    appContainer.resolve<TokenAuthProvider>().dispose();
    appContainer.resolve<HttpNetworkClient>().dispose();
    appContainer.resolve<ReportedConnectivityProvider>().dispose();
    appContainer.resolve<EventBus>().dispose();
  }
  _container.dispose();
  _container = SyzygyContainer();
  registeredResolvers.clear();
  _initialization = null;
}
