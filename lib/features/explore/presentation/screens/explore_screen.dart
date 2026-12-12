import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/food_card.dart';
import '../../../../core/widgets/marker_text.dart';
import 'alternatives_screen.dart';
import 'challenge_screen.dart';
import 'glossary_screen.dart';
import 'millets_screen.dart';

/// Learn & swap hub (bottom-nav tab).
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final best = context.select<SessionController, int>((s) => s.profile?.challengeBest ?? 0);
    void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 120),
        children: [
          Text('Learn & swap', style: AppTheme.display(size: 32, weight: FontWeight.w800)),
          const SizedBox(height: 6),
          MarkedLine(
            lead: 'become the person who ',
            marked: 'reads labels',
            style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 18),
          FoodRow(
            emoji: '🧠',
            tint: const Color(0xFFF2DE9C),
            title: 'Label challenge',
            caption: '8 ingredients · 2 mins',
            tag: best > 0 ? 'Best $best/8' : 'Play now',
            onTap: () => open(const ChallengeScreen()),
          ),
          FoodRow(
            emoji: '🔤',
            tint: const Color(0xFFDDEBCF),
            title: 'Ingredient glossary',
            caption: 'Every hidden name, explained',
            tag: 'Browse',
            onTap: () => open(const GlossaryScreen()),
          ),
          FoodRow(
            emoji: '🌾',
            tint: const Color(0xFFE6C48F),
            title: 'India’s millets',
            caption: 'Ragi, jowar & bajra',
            tag: 'Naturally GF',
            onTap: () => open(const MilletsScreen()),
          ),
          FoodRow(
            emoji: '🍪',
            tint: const Color(0xFFC79A78),
            title: 'Safe swaps',
            caption: 'Gluten-free picks people love',
            tag: 'Shop smarter',
            onTap: () => open(const AlternativesScreen()),
          ),
        ],
      ),
    );
  }
}
