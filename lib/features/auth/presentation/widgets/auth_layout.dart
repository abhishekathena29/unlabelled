import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';

/// Shared frame for the sign in / sign up / reset screens: a back button, a
/// plate peeking from the top-right, a serif title and a highlighted subtitle.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitleLead,
    required this.subtitleMarked,
    required this.emoji,
    required this.children,
    this.footer,
  });

  final String title;
  final String subtitleLead;
  final String subtitleMarked;
  final String emoji;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return AppScaffold(
      body: Stack(
        children: [
          Positioned(top: -50, right: -60, child: Plate(emoji: emoji, size: 230, tint: const Color(0xFFCFE0B4))),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: canPop
                      ? RoundIconButton(icon: Icons.chevron_left_rounded, onPressed: () => Navigator.of(context).maybePop())
                      : const SizedBox(height: 44),
                ),
                const SizedBox(height: 96),
                Text(title, style: AppTheme.display(size: 36, weight: FontWeight.w800)),
                const SizedBox(height: 10),
                MarkedLine(
                  lead: subtitleLead,
                  marked: subtitleMarked,
                  style: AppTheme.display(size: 16, weight: FontWeight.w500, color: AppColors.inkSoft),
                ),
                const SizedBox(height: 30),
                ...children,
                if (footer != null) ...[const SizedBox(height: 20), footer!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Already have an account? Sign in" style footer.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.prompt, required this.action, required this.onTap});

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(prompt, style: const TextStyle(color: AppColors.inkSoft)),
        TextButton(onPressed: onTap, child: MarkerText(action, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary))),
      ],
    );
  }
}
