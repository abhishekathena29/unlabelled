import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/verdict.dart';

/// Visual treatment for each verdict – kept out of the domain layer.
extension VerdictStyle on Verdict {
  Color get color => switch (this) {
    Verdict.contains => AppColors.danger,
    Verdict.hidden => AppColors.warning,
    Verdict.cross => AppColors.cross,
    Verdict.usuallyFine => AppColors.calm,
    Verdict.notFlagged => AppColors.safe,
  };

  Color get background => switch (this) {
    Verdict.contains => AppColors.dangerBg,
    Verdict.hidden => AppColors.warningBg,
    Verdict.cross => AppColors.crossBg,
    Verdict.usuallyFine => AppColors.calmBg,
    Verdict.notFlagged => AppColors.safeBg,
  };

  IconData get icon => switch (this) {
    Verdict.contains => Icons.error_outline_rounded,
    Verdict.hidden => Icons.help_outline_rounded,
    Verdict.cross => Icons.warning_amber_rounded,
    Verdict.usuallyFine => Icons.spa_outlined,
    Verdict.notFlagged => Icons.check_circle_outline_rounded,
  };

  /// Emoji used on the plate for an ingredient with this verdict.
  String get emoji => switch (this) {
    Verdict.contains => '🌾',
    Verdict.hidden => '🔍',
    Verdict.cross => '🏭',
    Verdict.usuallyFine => '🍃',
    Verdict.notFlagged => '🌱',
  };
}

/// Small rounded status label.
class VerdictBadge extends StatelessWidget {
  const VerdictBadge(this.verdict, {super.key, this.label});
  final Verdict verdict;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: verdict.background, borderRadius: AppShapes.leaf(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(verdict.icon, size: 14, color: verdict.color),
          const SizedBox(width: 4),
          Text(
            label ?? verdict.shortLabel,
            style: TextStyle(color: verdict.color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
