import 'package:flutter/material.dart';
import 'package:syzygy_services_flutter/syzygy_services_flutter.dart';

import 'app.dart';
import 'core/crash_reporting.dart';
import 'di/app_module.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDI();
  installCrashHandlers(appContainer.resolve<CrashReporter>());
  runApp(const App());
}
