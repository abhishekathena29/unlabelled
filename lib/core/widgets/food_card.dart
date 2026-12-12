import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'marker_text.dart';
import 'plate.dart';

/// Vertical card with a plate spilling over its top edge, a title, a caption,
/// a highlighted tag and a round action – the "Recommended for you" card.
class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.emoji,
    required this.tint,
    required this.title,
    required this.caption,
    required this.tag,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.onTap,
    this.onAction,
    this.width = 172,
  });

  final String emoji;
  final Color tint;
  final String title;
  final String caption;
  final String tag;
  final IconData actionIcon;
  final VoidCallback? onTap;
  final VoidCallback? onAction;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final plateSize = (width ?? 172) * 0.72;
    return SizedBox(
      width: width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(top: plateSize * 0.42),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(26),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14, plateSize * 0.66, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, weight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 12, weight: FontWeight.w400, color: AppColors.inkSoft)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: MarkerText(tag, style: AppTheme.display(size: 14, weight: FontWeight.w800)),
                            ),
                          ),
                          RoundIconButton(icon: actionIcon, size: 40, onPressed: onAction ?? onTap),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, child: Center(child: Plate(emoji: emoji, tint: tint, size: plateSize))),
        ],
      ),
    );
  }
}

/// Horizontal row: plate on the left, title + caption + highlighted tag, and
/// a round action on the right – the "On the menu" row.
class FoodRow extends StatelessWidget {
  const FoodRow({
    super.key,
    required this.emoji,
    required this.tint,
    required this.title,
    required this.caption,
    required this.tag,
    this.tagColor = AppColors.marker,
    this.actionIcon = Icons.arrow_forward_rounded,
    this.onTap,
    this.trailingBadge,
  });

  final String emoji;
  final Color tint;
  final String title;
  final String caption;
  final String tag;
  final Color tagColor;
  final IconData actionIcon;
  final VoidCallback? onTap;
  final Widget? trailingBadge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Plate(emoji: emoji, tint: tint, size: 92),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15.5, weight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(caption, style: AppTheme.display(size: 12.5, weight: FontWeight.w400, color: AppColors.inkSoft)),
                  const SizedBox(height: 10),
                  MarkerText(tag, color: tagColor, style: AppTheme.display(size: 14, weight: FontWeight.w800)),
                ],
              ),
            ),
            Column(
              children: [
                ?trailingBadge,
                RoundIconButton(icon: actionIcon, size: 44, onPressed: onTap),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
