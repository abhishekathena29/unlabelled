import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/marker_text.dart';
import '../../../../core/widgets/plate.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroHeight = (size.height * 0.5).clamp(320.0, 470.0);

    return AppScaffold(
      body: Column(
        children: [
          SizedBox(height: heroHeight, child: _HeroPlates(width: size.width)),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(),
                    Text(
                      'Food labels,\ndecoded',
                      textAlign: TextAlign.center,
                      style: AppTheme.display(size: 40, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    MarkedLine(
                      lead: 'hidden gluten, found ',
                      marked: 'in seconds',
                      textAlign: TextAlign.center,
                      style: AppTheme.display(size: 17, weight: FontWeight.w500),
                    ),
                    const Spacer(flex: 2),
                    LeafButton(
                      label: 'Get started',
                      badgeIcon: Icons.lock_open_rounded,
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignInScreen())),
                      child: const Text.rich(
                        TextSpan(
                          text: 'I already have an account · ',
                          style: TextStyle(color: AppColors.inkSoft, fontWeight: FontWeight.w500),
                          children: [TextSpan(text: 'Sign in', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800))],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Overlapping plates on a pale tiled "table", fading into the background –
/// the photo composition from the design.
class _HeroPlates extends StatelessWidget {
  const _HeroPlates({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, Colors.white, Colors.transparent],
        stops: [0, 0.8, 1],
      ).createShader(r),
      blendMode: BlendMode.dstIn,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(child: CustomPaint(painter: _TilePainter())),
          Positioned(top: 40, right: -width * 0.12, child: Plate(emoji: '🥗', size: width * 0.78, tint: const Color(0xFFB9D59C))),
          Positioned(bottom: 10, left: -width * 0.1, child: Plate(emoji: '🍚', size: width * 0.5, tint: const Color(0xFFEFE6CF))),
          Positioned(top: width * 0.3, left: width * 0.1, child: Plate(emoji: '🧂', size: width * 0.2, tint: const Color(0xFFF7F3EA))),
        ],
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF4F2EC));
    final line = Paint()
      ..color = const Color(0xFFE2DED3)
      ..strokeWidth = 1.2;
    const step = 56.0;
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height * 0.6, 0), line);
      canvas.drawLine(Offset(x + size.height * 0.6, size.height), Offset(x, 0), line);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
