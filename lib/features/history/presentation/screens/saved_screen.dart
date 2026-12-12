import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/food_card.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../explore/data/explore_content.dart';
import '../../../explore/presentation/screens/alternatives_screen.dart';
import '../../application/history_controller.dart';
import '../widgets/scan_tile.dart';

/// Favourite scans and saved swaps (bottom-nav tab).
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favourites = context.watch<HistoryController>().favourites;
    final session = context.watch<SessionController>();
    final favAlts = session.profile?.favouriteAlternatives ?? const <String>{};
    final swaps = alternatives.where((a) => favAlts.contains(a.name)).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
        children: [
          Text('Saved', style: AppTheme.display(size: 32, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          MarkedLine(
            lead: 'the products you ',
            marked: 'trust',
            style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
          ),
          if (favourites.isEmpty && swaps.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: EmptyState(
                emoji: '💚',
                title: 'Nothing saved yet',
                message: 'Tap the heart on a scan result or a safe swap to keep it here.',
              ),
            ),
          if (favourites.isNotEmpty) ...[
            const SectionHeader(lead: 'Saved ', marked: 'scans'),
            for (final r in favourites) ScanTile(result: r),
          ],
          if (swaps.isNotEmpty) ...[
            SectionHeader(
              lead: 'Saved ',
              marked: 'swaps',
              trailing: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlternativesScreen())),
                child: const Text('See all'),
              ),
            ),
            for (final a in swaps)
              FoodRow(
                emoji: a.emoji,
                tint: a.tint,
                title: a.name,
                caption: a.tags,
                tag: '★ ${a.rating}',
                actionIcon: Icons.favorite_rounded,
                onTap: () => session.toggleFavouriteAlternative(a.name),
              ),
          ],
        ],
      ),
    );
  }
}
