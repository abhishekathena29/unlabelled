import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/pill_chip.dart';
import '../../../../core/widgets/plate.dart';
import '../../../profile/domain/user_profile.dart';
import '../../../scan/domain/allergen.dart';

/// Grid of allergen tiles, each a small plate with a check badge when chosen.
class AllergenPicker extends StatelessWidget {
  const AllergenPicker({super.key, required this.selected, required this.onToggle});

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.82,
      children: [
        for (final a in allergens) _AllergenTile(allergen: a, selected: selected.contains(a.id), onTap: () => onToggle(a.id)),
      ],
    );
  }
}

class _AllergenTile extends StatelessWidget {
  const _AllergenTile({required this.allergen, required this.selected, required this.onTap});

  final Allergen allergen;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryLight : AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 1.6 : 1),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: onTap,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Plate(emoji: allergen.emoji, tint: allergen.tint, size: 58, shadow: false),
                    const SizedBox(height: 8),
                    Text(allergen.name, style: AppTheme.display(size: 14.5, weight: FontWeight.w600)),
                    if (allergen.subtitle != null)
                      Text(allergen.subtitle!, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (selected)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2),
              ),
              child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            ),
          ),
      ],
    );
  }
}

/// Lets the user add their own words to flag, e.g. "palm oil" or "MSG".
class CustomAvoidEditor extends StatefulWidget {
  const CustomAvoidEditor({super.key, required this.words, required this.onChanged, this.hint = 'Add an ingredient, e.g. palm oil'});

  final List<String> words;
  final String hint;
  final ValueChanged<List<String>> onChanged;

  @override
  State<CustomAvoidEditor> createState() => _CustomAvoidEditorState();
}

class _CustomAvoidEditorState extends State<CustomAvoidEditor> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final w = _controller.text.trim().toLowerCase();
    if (w.isEmpty || widget.words.contains(w) || widget.words.length >= 20) return;
    widget.onChanged([...widget.words, w]);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(hintText: widget.hint),
              ),
            ),
            const SizedBox(width: 10),
            RoundIconButton(icon: Icons.add_rounded, filled: true, size: 52, onPressed: _add, tooltip: 'Add'),
          ],
        ),
        if (widget.words.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in widget.words)
                PillChip(
                  label: w,
                  selected: true,
                  icon: Icons.close_rounded,
                  onTap: () => widget.onChanged(widget.words.where((x) => x != w).toList()),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Vertical list of selectable condition cards.
class ConditionPicker extends StatelessWidget {
  const ConditionPicker({super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final c in healthConditions)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ConditionTile(condition: c, selected: c.label == selected, onTap: () => onSelected(c.label)),
          ),
      ],
    );
  }
}

class _ConditionTile extends StatelessWidget {
  const _ConditionTile({required this.condition, required this.selected, required this.onTap});

  final HealthCondition condition;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: AppShapes.leaf(22),
        border: Border.all(color: selected ? AppColors.primary : AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppShapes.leaf(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Text(condition.emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(condition.label,
                          style: AppTheme.display(size: 16, weight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink)),
                      const SizedBox(height: 2),
                      Text(condition.description,
                          style: TextStyle(fontSize: 13, color: selected ? Colors.white70 : AppColors.inkSoft)),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected ? AppColors.leaf : AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
