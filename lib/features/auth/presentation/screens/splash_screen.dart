import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Plate(emoji: '🌿', size: 130, tint: Color(0xFFB9D59C)),
            const SizedBox(height: 26),
            MarkerText('Unlabelled', style: AppTheme.display(size: 34, weight: FontWeight.w800)),
            const SizedBox(height: 28),
            const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.4)),
          ],
        ),
      ),
    );
  }
}
