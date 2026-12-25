import 'package:flutter/foundation.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

/// The default [CrashReporter]: discards everything.
///
/// Register your own implementation in `lib/di/app_module.dart` to send
/// reports to a crash-reporting service.
class NoOpCrashReporter implements CrashReporter {
  const NoOpCrashReporter();

  @override
  void recordError(
    Object error, {
    StackTrace? stackTrace,
    Map<String, String> metadata = const {},
  }) {}

  @override
  void recordFatal(
    Object error, {
    StackTrace? stackTrace,
    Map<String, String> metadata = const {},
  }) {}

  @override
  void setUserContext({String? userId, String? email}) {}

  @override
  void setCustomKey(String key, String value) {}

  @override
  void leaveBreadcrumb(String message, {Map<String, String>? metadata}) {}

  @override
  void clearBreadcrumbs() {}
}

/// Forwards uncaught framework and platform errors to [reporter].
void installCrashHandlers(CrashReporter reporter) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    reporter.recordError(details.exception, stackTrace: details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reporter.recordFatal(error, stackTrace: stack);
    // Unhandled: keep the platform's default reporting.
    return false;
  };
}
