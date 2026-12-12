import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class NavItem {
  const NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Icon-only bottom bar; the selected item sits in a filled deep green circle.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onTap, this.badges = const {}});

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  /// Index → count shown as a small green badge.
  final Map<int, int> badges;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        height: 70,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
          boxShadow: [BoxShadow(color: const Color(0xFF6B5A2E).withValues(alpha: 0.14), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < items.length; i++)
              Semantics(
                label: items[i].label,
                selected: i == index,
                button: true,
                child: Tooltip(
                  message: items[i].label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: i == index ? 48 : 40,
                            height: i == index ? 48 : 40,
                            decoration: BoxDecoration(color: i == index ? AppColors.primary : Colors.transparent, shape: BoxShape.circle),
                            child: Icon(items[i].icon, color: i == index ? Colors.white : AppColors.ink, size: 24),
                          ),
                          if ((badges[i] ?? 0) > 0)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(minWidth: 18),
                                decoration: BoxDecoration(
                                  color: AppColors.leaf,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.surface, width: 1.5),
                                ),
                                child: Text(
                                  '${badges[i]! > 9 ? '9+' : badges[i]}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
