import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/food_card.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../../core/widgets/scan_frame.dart';
import '../../../explore/presentation/screens/alternatives_screen.dart';
import '../../../explore/presentation/screens/challenge_screen.dart';
import '../../../explore/presentation/screens/glossary_screen.dart';
import '../../../explore/presentation/screens/millets_screen.dart';
import '../../../history/application/history_controller.dart';
import '../../../history/presentation/widgets/scan_tile.dart';
import '../../../profile/presentation/screens/edit_preferences_screen.dart';
import '../../../scan/application/scan_flow.dart';
import '../../../scan/domain/allergen.dart';
import '../../../scan/domain/scan_result.dart';

/// Tab indices in [HomeShell].
abstract final class HomeTabs {
  static const explore = 1;
  static const history = 2;
  static const profile = 4;
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenTab});
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final history = context.watch<HistoryController>();
    final profile = session.profile;
    void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 120),
        children: [
          // ── Top bar ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                PopupMenuButton<int>(
                  icon: const Icon(Icons.more_vert_rounded, color: AppColors.ink),
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  onSelected: (v) => switch (v) {
                    0 => open(const EditPreferencesScreen()),
                    1 => open(const GlossaryScreen()),
                    _ => openScanSource(context, ScanSource.paste),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 0, child: Text('Edit what I avoid')),
                    PopupMenuItem(value: 1, child: Text('Ingredient glossary')),
                    PopupMenuItem(value: 2, child: Text('Paste ingredients')),
                  ],
                ),
                Expanded(
                  child: Text(
                    'Hello ${firstName(session.displayName)}!',
                    textAlign: TextAlign.center,
                    style: AppTheme.display(size: 16, weight: FontWeight.w600),
                  ),
                ),
                GestureDetector(
                  onTap: () => onOpenTab(HomeTabs.profile),
                  child: CircleAvatar(
                    radius: 21,
                    backgroundColor: AppColors.primary,
                    child: Text(initials(session.displayName), style: AppTheme.display(size: 15, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text('What are we\ndecoding today?', style: AppTheme.display(size: 30, weight: FontWeight.w800)),
          ),
          const SizedBox(height: 16),

          // ── Avoid list chips ───────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                for (final id in profile?.avoid ?? const <String>{})
                  Padding(padding: const EdgeInsets.only(right: 10), child: PillChip(label: avoidName(id), selected: true)),
                for (final w in profile?.customAvoid ?? const <String>[])
                  Padding(padding: const EdgeInsets.only(right: 10), child: PillChip(label: w, selected: true)),
                PillChip(label: 'Edit', icon: Icons.tune_rounded, onTap: () => open(const EditPreferencesScreen())),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Scan hero ──────────────────────────────────────────────
          const Padding(padding: EdgeInsets.symmetric(horizontal: 22), child: _ScanHero()),

          // ── Recommended ────────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: SectionHeader(lead: 'Recommended ', marked: 'for you', padding: EdgeInsets.only(top: 28, bottom: 4)),
          ),
          SizedBox(
            height: 262,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
              children: [
                FoodCard(
                  emoji: '🧠',
                  tint: const Color(0xFFF2DE9C),
                  title: 'Label challenge',
                  caption: '8 ingredients · 2 mins',
                  tag: (profile?.challengeBest ?? 0) > 0 ? 'Best ${profile!.challengeBest}/8' : 'Play',
                  onTap: () => open(const ChallengeScreen()),
                ),
                const SizedBox(width: 14),
                FoodCard(
                  emoji: '🌾',
                  tint: const Color(0xFFE6C48F),
                  title: 'India’s millets',
                  caption: 'Naturally gluten-free',
                  tag: 'Learn',
                  onTap: () => open(const MilletsScreen()),
                ),
                const SizedBox(width: 14),
                FoodCard(
                  emoji: '🍪',
                  tint: const Color(0xFFC79A78),
                  title: 'Safe swaps',
                  caption: 'Gluten-free favourites',
                  tag: 'Browse',
                  onTap: () => open(const AlternativesScreen()),
                ),
                const SizedBox(width: 14),
                FoodCard(
                  emoji: '🔤',
                  tint: const Color(0xFFDDEBCF),
                  title: 'Hidden names',
                  caption: 'The glossary',
                  tag: 'Explore',
                  onTap: () => open(const GlossaryScreen()),
                ),
              ],
            ),
          ),

          // ── Recent scans ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  lead: 'Recent ',
                  marked: 'scans',
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  trailing: history.scans.isEmpty
                      ? null
                      : TextButton(onPressed: () => onOpenTab(HomeTabs.history), child: const Text('See all')),
                ),
                if (history.loading)
                  const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                else if (history.scans.isEmpty)
                  CreamCard(
                    elevated: false,
                    color: AppColors.surface.withValues(alpha: 0.7),
                    child: const Row(
                      children: [
                        Text('🥣', style: TextStyle(fontSize: 34)),
                        SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Your decoded labels will appear here. Start with any pack in your kitchen!',
                            style: TextStyle(color: AppColors.inkSoft, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final r in history.scans.take(3)) ScanTile(result: r),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanHero extends StatelessWidget {
  const _ScanHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Scan a label', style: AppTheme.display(size: 22, weight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                const Text(
                  'We’ll spot malt, modified starch & 40+ other hidden names for gluten.',
                  style: TextStyle(color: Color(0xFFCFE3C8), height: 1.4, fontSize: 13.5),
                ),
                const SizedBox(height: 16),
                Material(
                  color: AppColors.leaf,
                  borderRadius: AppShapes.leaf(20),
                  child: InkWell(
                    borderRadius: AppShapes.leaf(20),
                    onTap: () => startScan(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Start scanning', style: AppTheme.display(size: 15, weight: FontWeight.w700, color: AppColors.primary)),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => startScan(context),
            child: SizedBox(
              width: 96,
              height: 110,
              child: ScanFrame(
                color: AppColors.leaf,
                strokeWidth: 3.5,
                length: 24,
                child: Center(
                  child: RoundIconButton(
                    icon: Icons.document_scanner_outlined,
                    background: Colors.white.withValues(alpha: 0.12),
                    iconColor: Colors.white,
                    size: 56,
                    onPressed: () => startScan(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
