import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/feedback.dart';
import '../../domain/allergen.dart';
import '../../domain/scan_result.dart';
import '../screens/ingredient_detail_screen.dart';

/// Colours for the user's own marks, kept beside the verdict styles.
extension IngredientMarkStyle on IngredientMark {
  Color get color => switch (this) {
    IngredientMark.allergen => AppColors.danger,
    IngredientMark.avoid => AppColors.warning,
    IngredientMark.none => AppColors.inkSoft,
  };

  Color get background => switch (this) {
    IngredientMark.allergen => AppColors.dangerBg,
    IngredientMark.avoid => AppColors.warningBg,
    IngredientMark.none => AppColors.surface,
  };

  String get label => switch (this) {
    IngredientMark.allergen => 'Your allergen',
    IngredientMark.avoid => 'You avoid this',
    IngredientMark.none => 'Not marked',
  };
}

/// Lets the user put an ingredient from a scan on their allergen or avoid
/// list, or take it off. Every result updates as soon as the profile does.
Future<void> showIngredientMarkSheet(BuildContext context, LabelItem item) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _IngredientMarkSheet(item: item),
);

class _IngredientMarkSheet extends StatefulWidget {
  const _IngredientMarkSheet({required this.item});
  final LabelItem item;

  @override
  State<_IngredientMarkSheet> createState() => _IngredientMarkSheetState();
}

class _IngredientMarkSheetState extends State<_IngredientMarkSheet> {
  late final _word = TextEditingController(text: _initialWord());
  bool _busy = false;

  /// Prefer the word the user already marked, so "clear" removes it.
  String _initialWord() {
    for (final k in widget.item.personal) {
      if (k.startsWith(allergenPrefix) || k.startsWith(customPrefix)) return avoidName(k);
    }
    return cleanIngredientName(widget.item.text);
  }

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _mark(IngredientMark mark) async {
    final word = _word.text.trim().toLowerCase();
    if (word.length < 2) {
      showAppSnack(context, 'Enter the ingredient to look for.');
      return;
    }
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<SessionController>().markIngredient(word, mark);
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (mark) {
            IngredientMark.allergen => '“$word” added to your allergens.',
            IngredientMark.avoid => '“$word” added to your avoid list.',
            IngredientMark.none => '“$word” is no longer flagged.',
          }),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showAppSnack(context, 'Couldn’t save. Please try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final profile = context.watch<SessionController>().profile;
    final word = _word.text.trim().toLowerCase();
    final current = (profile?.customAllergens.contains(word) ?? false)
        ? IngredientMark.allergen
        : (profile?.customAvoid.contains(word) ?? false)
        ? IngredientMark.avoid
        : IngredientMark.none;
    // Matches through a built-in allergen (e.g. "whey" → Dairy) can only be
    // changed in the profile, not here.
    final builtIn = item.personal.where((k) => allergenById(k) != null).map(avoidName).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(capitalise(item.text), style: AppTheme.display(size: 22, weight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              item.personalMark == IngredientMark.none ? 'Is this something you need to look out for?' : item.personalMark.label,
              style: TextStyle(
                color: item.personalMark == IngredientMark.none ? AppColors.inkSoft : item.personalMark.color,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (builtIn.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Flagged because you avoid ${builtIn.join(', ')}. Change that in Profile → What you avoid.',
                style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _word,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Word to look for on labels', hintText: 'e.g. soy lecithin'),
            ),
            const SizedBox(height: 16),
            _MarkOption(
              mark: IngredientMark.allergen,
              icon: Icons.error_outline_rounded,
              title: 'Mark as allergen',
              subtitle: 'Always flag it in red',
              selected: current == IngredientMark.allergen,
              onTap: _busy ? null : () => _mark(IngredientMark.allergen),
            ),
            _MarkOption(
              mark: IngredientMark.avoid,
              icon: Icons.do_not_disturb_on_outlined,
              title: 'Mark to avoid',
              subtitle: 'Flag it as something to check',
              selected: current == IngredientMark.avoid,
              onTap: _busy ? null : () => _mark(IngredientMark.avoid),
            ),
            if (current != IngredientMark.none)
              _MarkOption(
                mark: IngredientMark.none,
                icon: Icons.check_circle_outline_rounded,
                title: 'Clear mark',
                subtitle: 'Stop flagging it',
                selected: false,
                onTap: _busy ? null : () => _mark(IngredientMark.none),
              ),
            if (item.info?.explanation != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => IngredientDetailScreen(info: item.info!, labelText: item.text),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('What is this ingredient?'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MarkOption extends StatelessWidget {
  const _MarkOption({
    required this.mark,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IngredientMark mark;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? mark.background : AppColors.surface,
        borderRadius: AppShapes.leaf(20),
        child: InkWell(
          borderRadius: AppShapes.leaf(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: mark.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTheme.display(size: 15, weight: FontWeight.w700)),
                      Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                    ],
                  ),
                ),
                if (selected) Icon(Icons.check_rounded, color: mark.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
