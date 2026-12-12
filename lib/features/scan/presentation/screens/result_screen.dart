import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/hero_header.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../explore/presentation/screens/alternatives_screen.dart';
import '../../../history/application/history_controller.dart';
import '../../application/scan_flow.dart';
import '../../domain/allergen.dart';
import '../../domain/label_analyser.dart';
import '../../domain/scan_result.dart';
import '../../domain/verdict.dart';
import '../verdict_style.dart';
import '../widgets/flag_row.dart';
import '../widgets/ingredient_mark_sheet.dart';
import 'breakdown_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.initial});

  /// The result as first computed; the live Firestore copy (e.g. with an
  /// updated favourite flag) replaces it once available. An empty id means
  /// the user chose not to save it.
  final ScanResult initial;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late String _id = widget.initial.id;

  void _saveNow(HistoryController history) {
    final saved = history.save(widget.initial);
    if (saved.id.isEmpty) return;
    setState(() => _id = saved.id);
    showAppSnack(context, 'Saved to your history.');
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryController>();
    final profile = context.watch<SessionController>().profile;
    final base = history.byId(_id) ?? widget.initial.copyWith(id: _id);
    // Always check against the current lists so marks apply straight away.
    final result = profile == null
        ? base
        : base.withLists(selectedAllergens: profile.avoid, customAllergens: profile.customAllergens, customAvoid: profile.customAvoid);
    final flags = result.flags;
    final fine = result.byVerdict(Verdict.usuallyFine);
    final status = result.statusVerdict;
    final isSafe = status == Verdict.notFlagged;
    final safeAllergens = result.selectedAllergens
        .where((id) => id != 'gluten' && !result.otherAllergens.containsKey(id))
        .map(allergenById)
        .whereType<Allergen>()
        .toList();

    final (headline, explain) = switch (result.overall) {
      Verdict.contains => ('Contains gluten', 'This product is not safe for a gluten-free diet.'),
      Verdict.hidden => ('Check before eating', 'Some ingredients could hide gluten – verify the source.'),
      Verdict.cross => ('May contain gluten', 'Made alongside gluten, so traces are possible.'),
      _ =>
        result.allergenHits.isNotEmpty
            ? (result.statusLabel, 'No gluten found, but it has one of your allergens.')
            : result.avoidHits.isNotEmpty
            ? (result.statusLabel, 'No gluten or allergens found, but it has something you avoid.')
            : ('Looks safe for you', 'Nothing on this label matches a known gluten source.'),
    };

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                PlateHeroHeader(
                  emoji: result.emoji,
                  tint: Color(result.tint),
                  trailing: result.id.isEmpty
                      ? RoundIconButton(
                          icon: Icons.bookmark_add_outlined,
                          background: Colors.white.withValues(alpha: 0.7),
                          tooltip: 'Save to history',
                          onPressed: () => _saveNow(history),
                        )
                      : RoundIconButton(
                          icon: result.favourite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          iconColor: result.favourite ? AppColors.danger : AppColors.ink,
                          background: Colors.white.withValues(alpha: 0.7),
                          tooltip: result.favourite ? 'Remove from saved' : 'Save',
                          onPressed: () => history.toggleFavourite(result),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(result.productName, style: AppTheme.display(size: 30, weight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(status.icon, color: status.color, size: 22),
                          const SizedBox(width: 8),
                          MarkerText(
                            headline,
                            color: status.color.withValues(alpha: 0.35),
                            style: AppTheme.display(size: 18, weight: FontWeight.w700, color: status.color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        explain,
                        style: AppTheme.display(size: 15, weight: FontWeight.w400, color: AppColors.inkSoft).copyWith(height: 1.4),
                      ),
                      const SizedBox(height: 22),
                      StatRow(
                        items: [
                          StatItem(
                            icon: Icons.error_outline_rounded,
                            label: '${result.byVerdict(Verdict.contains).length} gluten',
                            color: AppColors.danger,
                          ),
                          StatItem(
                            icon: Icons.help_outline_rounded,
                            label: '${result.byVerdict(Verdict.hidden).length + result.byVerdict(Verdict.cross).length} to verify',
                            color: AppColors.warning,
                          ),
                          StatItem(icon: Icons.spa_outlined, label: '${fine.length} fine', color: AppColors.calm),
                          StatItem(icon: Icons.format_list_bulleted_rounded, label: '${result.items.length} items'),
                        ],
                      ),
                      if (flags.isNotEmpty) ...[
                        const SectionHeader(lead: 'Watch ', marked: 'out for'),
                        for (final f in flags) FlagRow(item: f),
                      ],
                      if (result.otherAllergens.isNotEmpty) ...[
                        const SectionHeader(lead: 'Also on ', marked: 'your list'),
                        CreamCard(
                          color: AppColors.dangerBg,
                          elevated: false,
                          child: BulletList(
                            color: AppColors.danger,
                            items: [
                              for (final k in result.allergenHits)
                                'Allergen: ${avoidName(k).toLowerCase()} (“${result.otherAllergens[k]}”)',
                              for (final k in result.avoidHits) 'You avoid: ${avoidName(k).toLowerCase()}',
                            ],
                          ),
                        ),
                      ],
                      const SectionHeader(lead: 'Every ', marked: 'ingredient'),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: Text(
                          'Tap one to mark it as an allergen or something you avoid.',
                          style: TextStyle(color: AppColors.inkSoft),
                        ),
                      ),
                      _IngredientChips(items: result.items),
                      if (fine.isNotEmpty) ...[
                        const SectionHeader(lead: 'Sounds scary, ', marked: 'isn’t'),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: Text('These sound worrying but are gluten-free in practice.', style: TextStyle(color: AppColors.inkSoft)),
                        ),
                        for (final f in fine) FlagRow(item: f),
                      ],
                      const SectionHeader(lead: 'Safe ', marked: 'for you'),
                      BulletList(
                        items: [
                          if (flags.isEmpty) 'No known gluten sources',
                          for (final a in safeAllergens) 'No ${a.name.toLowerCase()}',
                          for (final w in result.customAllergens.where((w) => !result.otherAllergens.containsKey('$allergenPrefix$w')))
                            'No $w',
                          for (final w in result.customAvoid.where((w) => !result.otherAllergens.containsKey('$customPrefix$w'))) 'No $w',
                          '${result.byVerdict(Verdict.notFlagged).length} ingredients with no known gluten source',
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Scanned ${timeAgo(result.scannedAt).toLowerCase()}',
                        style: const TextStyle(fontSize: 12.5, color: AppColors.inkFaint),
                      ),
                      const SizedBox(height: 20),
                      const Disclaimer(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.receipt_long_outlined,
                    size: 52,
                    tooltip: 'Full breakdown',
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => BreakdownScreen(result: result))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: isSafe
                        ? LeafButton(label: 'Scan another', icon: Icons.document_scanner_outlined, onPressed: () => startScan(context))
                        : LeafButton(
                            label: 'Find safe swaps',
                            icon: Icons.swap_horiz_rounded,
                            onPressed: () =>
                                Navigator.of(context)
                                    .push(MaterialPageRoute(builder: (_) => AlternativesScreen(forProduct: result.productName))),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Every ingredient as a chip, coloured by the user's mark (or the gluten
/// verdict when unmarked). Tapping opens the mark sheet.
class _IngredientChips extends StatelessWidget {
  const _IngredientChips({required this.items});
  final List<LabelItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          Builder(
            builder: (context) {
              final mark = item.personalMark;
              final verdict = item.verdict;
              final (fg, bg) = mark != IngredientMark.none
                  ? (mark.color, mark.background)
                  : verdict.isFlag
                  ? (verdict.color, verdict.background)
                  : (AppColors.ink, AppColors.surface);
              return ActionChip(
                backgroundColor: bg,
                side: BorderSide(color: fg == AppColors.ink ? AppColors.border : fg.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(borderRadius: AppShapes.leaf(14)),
                avatar: mark == IngredientMark.none ? null : Icon(Icons.flag_rounded, size: 16, color: fg),
                label: Text(
                  item.text,
                  style: TextStyle(color: fg, fontWeight: mark == IngredientMark.none ? FontWeight.w500 : FontWeight.w700),
                ),
                onPressed: () => showIngredientMarkSheet(context, item),
              );
            },
          ),
      ],
    );
  }
}
