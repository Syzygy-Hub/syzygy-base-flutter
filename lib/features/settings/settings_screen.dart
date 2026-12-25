import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import '../../config/app_config.dart';
import '../../di/app_module.dart';
import '../../navigation/app_router.dart';
import '../auth/domain/auth_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final config = appContainer.resolve<AppConfig>();

    return Scaffold(
      appBar: SyzygyAppBar(
        title: 'Settings',
        leading: AppBackButton(onPressed: () => context.go(AppRoutes.home)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            ListRow(title: 'Environment', subtitle: config.environment.name),
            ListRow(
              title: 'Server',
              subtitle: config.isDemo
                  ? 'Demo mode'
                  : config.apiBaseUrl.isEmpty
                  ? 'Not configured'
                  : config.apiBaseUrl,
            ),
            const SizedBox(height: AppSpacing.lg),
            DestructiveButton(
              label: 'Sign out',
              onPressed: () => appContainer.resolve<AuthRepository>().logout(),
            ),
          ],
        ),
      ),
    );
  }
}
