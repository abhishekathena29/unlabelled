import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/hero_header.dart';
import '../../domain/ingredient_info.dart';
import '../verdict_style.dart';

/// Explainer for one ingredient, laid out like a recipe detail page.
class IngredientDetailScreen extends StatelessWidget {
  const IngredientDetailScreen({super.key, required this.info, this.labelText});

  final IngredientInfo info;

  /// How the ingredient was written on the scanned label, if any.
  final String? labelText;

  @override
  Widget build(BuildContext context) {
    final v = info.verdict;
    final title = labelText != null && labelText!.length < 40 ? capitalise(labelText!) : info.name;
    return AppScaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          PlateHeroHeader(emoji: v.emoji, tint: v.background, height: 260),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.display(size: 30, weight: FontWeight.w800)),
                if (title != info.name) ...[
                  const SizedBox(height: 4),
                  Text('Matched as “${info.name}”', style: const TextStyle(color: AppColors.inkFaint, fontSize: 13)),
                ],
                const SizedBox(height: 10),
                Text(
                  info.reason,
                  style: AppTheme.display(size: 16, weight: FontWeight.w500, color: AppColors.ink).copyWith(height: 1.4),
                ),
                const SizedBox(height: 22),
                StatRow(
                  items: [
                    StatItem(icon: v.icon, label: v.shortLabel, color: v.color),
                    StatItem(icon: Icons.translate_rounded, label: '${info.otherNames.length} other names'),
                    StatItem(icon: Icons.shopping_basket_outlined, label: 'In ${info.foundIn.length} food types'),
                  ],
                ),
                if (info.explanation != null) ...[
                  const SectionHeader(lead: 'Why it ', marked: 'matters'),
                  Text(info.explanation!, style: AppTheme.display(size: 15, weight: FontWeight.w400).copyWith(height: 1.55)),
                ],
                if (info.tip != null) ...[
                  const SizedBox(height: 16),
                  CreamCard(
                    color: AppColors.primaryLight,
                    elevated: false,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(info.tip!, style: const TextStyle(color: AppColors.primary, height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],
                if (info.otherNames.isNotEmpty) ...[
                  const SectionHeader(lead: 'Other names ', marked: 'to look for'),
                  BulletList(items: info.otherNames),
                ],
                if (info.foundIn.isNotEmpty) ...[
                  const SectionHeader(lead: 'Commonly ', marked: 'found in'),
                  BulletList(items: info.foundIn),
                ],
                const SizedBox(height: 24),
                const Disclaimer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
