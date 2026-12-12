import 'package:flutter/material.dart';

import 'buttons.dart';
import 'plate.dart';

/// Top of a detail screen: a large plate spilling off the top-right corner on
/// a pale "table", with a round back button and optional trailing action.
class PlateHeroHeader extends StatelessWidget {
  const PlateHeroHeader({super.key, required this.emoji, required this.tint, this.trailing, this.height = 300});

  final String emoji;
  final Color tint;
  final Widget? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: height + top,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [const Color(0xFFF4F2EC), const Color(0xFFF4F2EC).withValues(alpha: 0)],
                  stops: const [0.6, 1],
                ),
              ),
            ),
          ),
          Positioned(top: top - 10, right: -w * 0.14, child: Plate(emoji: emoji, tint: tint, size: height * 1.0)),
          Positioned(
            top: top + 12,
            left: 20,
            right: 20,
            child: Row(
              children: [
                RoundIconButton(
                  icon: Icons.chevron_left_rounded,
                  background: Colors.white.withValues(alpha: 0.7),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                ?trailing,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
