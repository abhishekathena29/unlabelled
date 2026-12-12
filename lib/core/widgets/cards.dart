import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'marker_text.dart';

/// Soft cream card with a gentle shadow.
class CreamCard extends StatelessWidget {
  const CreamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color = AppColors.surface,
    this.radius = AppShapes.card,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;
  final BorderRadius radius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: elevated
            ? [BoxShadow(color: const Color(0xFF6B5A2E).withValues(alpha: 0.10), blurRadius: 24, offset: const Offset(0, 10))]
            : null,
      ),
      child: Material(
        color: color,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Section heading with an optional highlighted phrase:
/// `SectionHeader(lead: 'For ', marked: 'the sauce')`.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, this.lead = '', required this.marked, this.trailing, this.padding = const EdgeInsets.only(top: 26, bottom: 12)});

  final String lead;
  final String marked;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: MarkedLine(lead: lead, marked: marked, style: AppTheme.display(size: 17, weight: FontWeight.w700)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Icon over a short caption – the "50 mins · 2 servings · 250 kcal" row.
class StatItem extends StatelessWidget {
  const StatItem({super.key, required this.icon, required this.label, this.color = AppColors.ink});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTheme.display(size: 12.5, weight: FontWeight.w500, color: color),
        ),
      ],
    );
  }
}

class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.items});
  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final i in items) Expanded(child: i)],
    );
  }
}

/// A dotted list of short lines.
class BulletList extends StatelessWidget {
  const BulletList({super.key, required this.items, this.color = AppColors.ink});
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 6, right: 12),
                  child: Container(width: 4.5, height: 4.5, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                ),
                Expanded(child: Text(i, style: AppTheme.display(size: 14.5, weight: FontWeight.w400, color: color).copyWith(height: 1.4))),
              ],
            ),
          ),
      ],
    );
  }
}
