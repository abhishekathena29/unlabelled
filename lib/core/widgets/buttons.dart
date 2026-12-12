import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Primary call-to-action: a deep green leaf-shaped button. An optional
/// [badgeIcon] sits in a bright green circle overlapping the right edge, like
/// the "Get started" button in the design.
class LeafButton extends StatelessWidget {
  const LeafButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.badgeIcon,
    this.loading = false,
    this.outlined = false,
    this.height = 58,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? badgeIcon;
  final bool loading;
  final bool outlined;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final fg = outlined ? AppColors.primary : Colors.white;
    final radius = AppShapes.leaf(height / 2.4);

    final button = AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled || loading ? 1 : 0.45,
      child: Material(
        color: outlined ? Colors.transparent : AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: outlined ? const BorderSide(color: AppColors.primary, width: 1.4) : BorderSide.none,
        ),
        elevation: outlined ? 0 : 4,
        shadowColor: AppColors.primary.withValues(alpha: 0.35),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: SizedBox(
            height: height,
            width: expand ? double.infinity : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: badgeIcon != null ? 40 : 24),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
                  else ...[
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(color: fg, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (icon != null) ...[const SizedBox(width: 10), Icon(icon, color: fg, size: 21)],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (badgeIcon == null) return button;
    return Padding(
      padding: const EdgeInsets.only(right: 18),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: -22,
            top: height / 2 - 4,
            child: IgnorePointer(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.leaf,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.leaf.withValues(alpha: 0.35), width: 5, strokeAlign: BorderSide.strokeAlignOutside),
                ),
                child: Icon(badgeIcon, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular icon button. Outlined by default (like the cart / back buttons in
/// the design); [filled] gives the dark green "+" style.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.filled = false,
    this.size = 44,
    this.iconColor,
    this.background,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;
  final double size;
  final Color? iconColor;
  final Color? background;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: background ?? (filled ? AppColors.primary : Colors.transparent),
      shape: CircleBorder(
        side: filled || background != null ? BorderSide.none : const BorderSide(color: AppColors.ink, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.48, color: iconColor ?? (filled ? Colors.white : AppColors.ink)),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}
