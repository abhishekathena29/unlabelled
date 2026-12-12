import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/scan_result.dart';
import '../screens/ingredient_detail_screen.dart';
import '../verdict_style.dart';

/// One flagged ingredient with its reason; taps through to the explainer.
class FlagRow extends StatelessWidget {
  const FlagRow({super.key, required this.item});
  final LabelItem item;

  @override
  Widget build(BuildContext context) {
    final info = item.info;
    final v = item.verdict;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppShapes.leaf(20),
        child: InkWell(
          borderRadius: AppShapes.leaf(20),
          onTap: info == null
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => IngredientDetailScreen(info: info, labelText: item.text),
                  ),
                ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: v.background, shape: BoxShape.circle),
                  child: Icon(v.icon, color: v.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(capitalise(item.text), style: AppTheme.display(size: 15, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(item.displayReason, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.35)),
                    ],
                  ),
                ),
                if (info != null) const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
