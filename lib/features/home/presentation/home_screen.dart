import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../navigation/app_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SyzygyAppBar(title: AppConstants.appName),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SectionHeader(title: 'Welcome!'),
            ListRow(
              title: 'Settings',
              subtitle: 'Environment and sign out',
              leading: const Icon(Icons.settings_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.settings),
            ),
          ],
        ),
      ),
    );
  }
}
