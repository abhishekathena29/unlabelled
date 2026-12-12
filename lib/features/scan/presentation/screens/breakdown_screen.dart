import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../domain/scan_result.dart';
import '../../domain/verdict.dart';
import '../../domain/allergen.dart';
import '../verdict_style.dart';
import '../widgets/ingredient_mark_sheet.dart';

class BreakdownScreen extends StatelessWidget {
  const BreakdownScreen({super.key, required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: RoundIconButton(icon: Icons.chevron_left_rounded, size: 40, onPressed: () => Navigator.pop(context)),
          ),
        ),
        leadingWidth: 64,
        title: const Text('Ingredient breakdown'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
        children: [
          const SectionHeader(lead: 'Your label, ', marked: 'decoded', padding: EdgeInsets.only(top: 8, bottom: 12)),
          _DecodedLabel(result: result),
          const SizedBox(height: 12),
          const _Legend(),
          const SectionHeader(lead: 'Every ', marked: 'ingredient'),
          CreamCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < result.items.length; i++) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  _IngredientRow(item: result.items[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Disclaimer(),
        ],
      ),
    );
  }
}

/// The original list, re-rendered with each flag highlighted in place.
class _DecodedLabel extends StatelessWidget {
  const _DecodedLabel({required this.result});
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[
      const TextSpan(
        text: 'Ingredients: ',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
    ];
    for (var i = 0; i < result.items.length; i++) {
      final item = result.items[i];
      final highlighted = item.verdict != Verdict.notFlagged;
      spans.add(
        TextSpan(
          text: item.text,
          style: highlighted
              ? TextStyle(
                  backgroundColor: item.verdict.background,
                  color: item.verdict.color,
                  fontWeight: FontWeight.w800,
                  decoration: TextDecoration.underline,
                  decorationColor: item.verdict.color,
                  decorationThickness: 2,
                )
              : null,
        ),
      );
      spans.add(TextSpan(text: i == result.items.length - 1 ? '.' : ', '));
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF6),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Text.rich(
        TextSpan(children: spans),
        style: AppTheme.display(size: 15, weight: FontWeight.w400).copyWith(height: 1.65),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final v in [Verdict.contains, Verdict.hidden, Verdict.cross, Verdict.usuallyFine])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: v.color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(v.label, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
            ],
          ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.item});
  final LabelItem item;

  @override
  Widget build(BuildContext context) {
    final v = item.verdict;
    final info = item.info;
    final mark = item.personalMark;
    return InkWell(
      onTap: () => showIngredientMarkSheet(context, item),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: v.background, shape: BoxShape.circle),
              child: Icon(v.icon, color: v.color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(capitalise(item.text), style: AppTheme.display(size: 14.5, weight: FontWeight.w600)),
                  if (mark != IngredientMark.none)
                    Text(
                      mark.label,
                      style: TextStyle(color: mark.color, fontWeight: FontWeight.w700, fontSize: 12.5),
                    ),
                  if (v != Verdict.notFlagged || info != null) ...[
                    const SizedBox(height: 2),
                    if (v != Verdict.notFlagged)
                      Text(
                        v.label,
                        style: TextStyle(color: v.color, fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    Text(item.displayReason, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                  ],
                ],
              ),
            ),
            if (mark != IngredientMark.none)
              Icon(Icons.flag_rounded, color: mark.color, size: 20)
            else if (v == Verdict.notFlagged)
              const Text(
                'Safe',
                style: TextStyle(color: AppColors.safe, fontWeight: FontWeight.w700, fontSize: 13),
              )
            else
              const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}
