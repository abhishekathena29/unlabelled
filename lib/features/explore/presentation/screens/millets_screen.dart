import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';
import '../../data/explore_content.dart';

class MilletsScreen extends StatelessWidget {
  const MilletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const BackAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
        children: [
          Text('India’s gluten-free\ngrains', style: AppTheme.display(size: 30, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          MarkedLine(
            lead: 'the problem is image, ',
            marked: 'not safety',
            style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          for (final m in millets) ...[
            CreamCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Plate(emoji: m.emoji, tint: m.tint, size: 76),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MarkerText(m.name, style: AppTheme.display(size: 20, weight: FontWeight.w800)),
                        Text(m.aka, style: const TextStyle(fontSize: 12.5, color: AppColors.inkFaint)),
                        const SizedBox(height: 6),
                        Text(m.benefit, style: const TextStyle(color: AppColors.ink, height: 1.35)),
                        const SizedBox(height: 6),
                        Text('Try it as: ${m.uses.join(', ')}', style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          const SectionHeader(lead: 'Myth ', marked: 'vs data'),
          for (final (myth, fact) in milletMyths) ...[
            CreamCard(
              elevated: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.close_rounded, color: AppColors.danger, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(myth, style: AppTheme.display(size: 14.5, weight: FontWeight.w600, color: AppColors.inkSoft).copyWith(fontStyle: FontStyle.italic))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_rounded, color: AppColors.safe, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(fact, style: const TextStyle(color: AppColors.ink, height: 1.4))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          const CreamCard(
            color: AppColors.warningBg,
            elevated: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Millets are naturally gluten-free, but packaged millet products can be milled alongside wheat. Scan the label to check for “may contain” warnings.',
                    style: TextStyle(color: AppColors.ink, height: 1.4, fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
