import 'package:flutter_test/flutter_test.dart';
import 'package:syzygy_base/config/app_config.dart';
import 'package:syzygy_base/di/app_module.dart';

import '../support/fakes.dart';

void main() {
  tearDown(resetDI);

  test('every registered type resolves', () async {
    await initDI(config: AppConfig(), secureStore: FakeSecureStore());

    expect(registeredResolvers, isNotEmpty);
    for (final resolve in registeredResolvers) {
      expect(resolve, returnsNormally);
    }
  });

  test('concurrent initialisation registers once', () async {
    final store = FakeSecureStore();
    final first = initDI(config: AppConfig(), secureStore: store);
    final second = initDI(config: AppConfig(), secureStore: store);

    expect(identical(first, second), isTrue);
    await first;
  });
}
