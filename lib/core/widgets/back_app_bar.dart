import 'package:flutter/material.dart';

import 'buttons.dart';

/// Transparent app bar with the round outlined back button.
class BackAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BackAppBar({super.key, this.title, this.actions});

  final String? title;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(child: RoundIconButton(icon: Icons.chevron_left_rounded, size: 40, onPressed: () => Navigator.maybePop(context))),
      ),
      leadingWidth: 64,
      title: title == null ? null : Text(title!),
      actions: actions,
    );
  }
}
