import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/food_card.dart';
import '../../../scan/domain/scan_result.dart';
import '../../../scan/presentation/screens/result_screen.dart';
import '../../../scan/presentation/verdict_style.dart';

/// A past scan as an "On the menu" row. Shared by Home, History and Saved.
class ScanTile extends StatelessWidget {
  const ScanTile({super.key, required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final v = result.statusVerdict;
    return FoodRow(
      emoji: result.emoji,
      tint: Color(result.tint),
      title: result.productName,
      caption: '${timeAgo(result.scannedAt)} · ${result.items.length} ingredients',
      tag: result.statusLabel,
      tagColor: v.color.withValues(alpha: 0.45),
      trailingBadge: result.favourite
          ? const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Icon(Icons.favorite_rounded, color: AppColors.danger, size: 18),
            )
          : null,
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(initial: result))),
    );
  }
}
