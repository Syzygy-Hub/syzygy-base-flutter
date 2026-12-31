import 'package:syzygy_foundation_flutter/syzygy_foundation_flutter.dart';

/// The default [AnalyticsProvider]: writes events to [logger] and sends nothing.
///
/// Release builds add no log destination, so it is silent there. Register your
/// own provider in `lib/di/app_module.dart` to send events to a service.
class LogAnalyticsProvider implements AnalyticsProvider {
  const LogAnalyticsProvider(this.logger);

  final LoggerProtocol logger;

  @override
  void track(AnalyticsEvent event) =>
      logger.debug('Analytics: ${event.name} ${event.properties}');

  @override
  void identify(String userId, Map<String, AnalyticsValue> traits) =>
      logger.debug('Analytics: identify');

  @override
  void reset() => logger.debug('Analytics: reset');
}
