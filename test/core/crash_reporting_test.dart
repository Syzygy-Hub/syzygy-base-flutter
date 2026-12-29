import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/core/crash_reporting.dart';
import 'package:syzygy_services_flutter/testing.dart';

void main() {
  test('uncaught errors reach the crash reporter', () {
    final flutterError = FlutterError.onError;
    final platformError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = flutterError;
      PlatformDispatcher.instance.onError = platformError;
    });
    FlutterError.onError = null;

    final reporter = InMemoryCrashReporter();
    installCrashHandlers(reporter);
    FlutterError.onError!(
      const FlutterErrorDetails(exception: FormatException('framework')),
    );
    final handled = PlatformDispatcher.instance.onError!(
      const FormatException('platform'),
      StackTrace.empty,
    );

    expect(handled, isFalse);
    expect(reporter.errors, hasLength(1));
    expect(reporter.fatals, hasLength(1));
  });
}
