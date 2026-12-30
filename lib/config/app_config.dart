import 'package:flutter/foundation.dart';

/// Which backend the build talks to.
enum AppEnvironment { dev, prod }

/// Build-time configuration, set with
/// `--dart-define-from-file=config/dev.json` (or `prod.json`).
class AppConfig {
  AppConfig({
    this.environment = AppEnvironment.dev,
    String apiBaseUrl = '',
    bool debugBuild = kDebugMode,
  }) : apiBaseUrl = apiBaseUrl.trim().replaceFirst(RegExp(r'/+$'), ''),
       // A release binary can never be turned into a debug one.
       isDebugBuild = kDebugMode && debugBuild;

  factory AppConfig.fromEnvironment() => AppConfig(
    environment:
        const String.fromEnvironment('APP_ENV', defaultValue: 'dev') == 'prod'
        ? AppEnvironment.prod
        : AppEnvironment.dev,
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
  );

  final AppEnvironment environment;

  /// The API base URL without a trailing slash. Empty when not configured.
  final String apiBaseUrl;

  final bool isDebugBuild;

  /// Whether [apiBaseUrl] may receive requests and the sign-in: an absolute https URL, or
  /// http to `localhost` or `127.0.0.1` in debug builds.
  bool get hasUsableBaseUrl {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || uri.host.isEmpty) return false;
    if (uri.scheme == 'https') return true;
    return isDebugBuild &&
        uri.scheme == 'http' &&
        (uri.host == 'localhost' || uri.host == '127.0.0.1');
  }

  /// Whether [apiBaseUrl] is a usable https URL: the only kind of address the
  /// session's tokens are sent to.
  bool get hasSecureBaseUrl =>
      hasUsableBaseUrl && Uri.parse(apiBaseUrl).scheme == 'https';
}
