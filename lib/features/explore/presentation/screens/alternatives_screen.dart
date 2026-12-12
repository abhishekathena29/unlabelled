import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/food_card.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../data/explore_content.dart';
import 'millets_screen.dart';

enum _AltFilter { all, millet, saved }

class AlternativesScreen extends StatefulWidget {
  const AlternativesScreen({super.key, this.forProduct});
  final String? forProduct;

  @override
  State<AlternativesScreen> createState() => _AlternativesScreenState();
}

class _AlternativesScreenState extends State<AlternativesScreen> {
  _AltFilter _filter = _AltFilter.all;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final favs = session.profile?.favouriteAlternatives ?? const <String>{};
    final list = alternatives.where((a) => switch (_filter) {
          _AltFilter.all => true,
          _AltFilter.millet => a.millet,
          _AltFilter.saved => favs.contains(a.name),
        }).toList();

    return AppScaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(child: RoundIconButton(icon: Icons.chevron_left_rounded, size: 40, onPressed: () => Navigator.pop(context))),
        ),
        leadingWidth: 64,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Safe swaps', style: AppTheme.display(size: 32, weight: FontWeight.w800)),
                const SizedBox(height: 6),
                MarkedLine(
                  lead: widget.forProduct == null ? 'typically free from ' : 'instead of ${widget.forProduct}, try ',
                  marked: widget.forProduct == null ? 'gluten' : 'these',
                  style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 18),
                CreamCard(
                  color: AppColors.primaryLight,
                  elevated: false,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MilletsScreen())),
                  child: const Row(
                    children: [
                      Text('🌾', style: TextStyle(fontSize: 30)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: [
                            TextSpan(text: 'Try India’s own grains. ', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
                            TextSpan(text: 'Ragi, jowar and bajra are naturally gluten-free.'),
                          ]),
                          style: TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.ink),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          PillChipBar<_AltFilter>(
            values: _AltFilter.values,
            selected: _filter,
            labelOf: (f) => switch (f) {
              _AltFilter.all => 'All',
              _AltFilter.millet => 'Millet-based',
              _AltFilter.saved => 'Saved',
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 16),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Text('Tap the heart on a swap to save it here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.inkSoft)),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = (c.maxWidth - 14) / 2;
                  return Wrap(
                    spacing: 14,
                    runSpacing: 16,
                    children: [
                      for (final a in list)
                        FoodCard(
                          width: w,
                          emoji: a.emoji,
                          tint: a.tint,
                          title: a.name,
                          caption: a.tags,
                          tag: '★ ${a.rating}',
                          actionIcon: favs.contains(a.name) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          onAction: () => session.toggleFavouriteAlternative(a.name),
                        ),
                    ],
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          const Text('Always check the label – recipes change.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: AppColors.inkFaint)),
        ],
      ),
    );
  }
}
