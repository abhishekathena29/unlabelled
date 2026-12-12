import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Outlined leaf-shaped chip; filled deep green when [selected].
class PillChip extends StatelessWidget {
  const PillChip({super.key, required this.label, this.selected = false, this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: AppShapes.leaf(18),
        border: Border.all(color: selected ? AppColors.primary : AppColors.ink.withValues(alpha: 0.75), width: 1.2),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppShapes.leaf(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 17, color: fg), const SizedBox(width: 6)],
                Text(label, style: GoogleFonts.fraunces(fontSize: 14, fontWeight: FontWeight.w600, color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A horizontally scrolling row of [PillChip]s.
class PillChipBar<T> extends StatelessWidget {
  const PillChipBar({super.key, required this.values, required this.selected, required this.labelOf, required this.onSelected, this.padding = const EdgeInsets.symmetric(horizontal: 22)});

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (final v in values)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: PillChip(label: labelOf(v), selected: v == selected, onTap: () => onSelected(v)),
            ),
        ],
      ),
    );
  }
}
