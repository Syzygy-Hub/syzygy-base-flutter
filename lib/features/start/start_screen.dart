import 'package:flutter/material.dart';
import 'package:syzygy_ui_flutter/syzygy_ui_flutter.dart';

import '../../core/constants/app_constants.dart';

/// The blank first screen. Replace it with your own.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          AppConstants.appName,
          style: AppTypography.headlineMedium(context),
        ),
      ),
    );
  }
}
