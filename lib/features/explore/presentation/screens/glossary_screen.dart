import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/back_app_bar.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../scan/domain/ingredient_db.dart';
import '../../../scan/domain/verdict.dart';
import '../../../scan/presentation/screens/ingredient_detail_screen.dart';
import '../../../scan/presentation/verdict_style.dart';

/// Searchable list of every ingredient the decoder knows about.
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  Verdict? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final list = ingredientDb.where((i) {
      if (_filter != null && i.verdict != _filter) return false;
      if (q.isEmpty) return true;
      return i.name.toLowerCase().contains(q) || i.aliases.any((a) => a.contains(q)) || i.otherNames.any((n) => n.toLowerCase().contains(q));
    }).toList();

    return AppScaffold(
      appBar: const BackAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ingredient glossary', style: AppTheme.display(size: 30, weight: FontWeight.w800)),
                const SizedBox(height: 6),
                MarkedLine(
                  lead: '${ingredientDb.length} names, ',
                  marked: 'plainly explained',
                  style: AppTheme.display(size: 15, weight: FontWeight.w500, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(hintText: 'Search maida, hing, E150…', prefixIcon: Icon(Icons.search_rounded)),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          PillChipBar<Verdict?>(
            values: const [null, Verdict.contains, Verdict.hidden, Verdict.usuallyFine, Verdict.notFlagged],
            selected: _filter,
            labelOf: (v) => v == null ? 'All' : v.shortLabel,
            onSelected: (v) => setState(() => _filter = v),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, i) {
                final info = list[i];
                final v = info.verdict;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: v.background, shape: BoxShape.circle),
                    child: Icon(v.icon, color: v.color, size: 22),
                  ),
                  title: Text(info.name, style: AppTheme.display(size: 15.5, weight: FontWeight.w700)),
                  subtitle: Text(info.reason, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => IngredientDetailScreen(info: info))),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
