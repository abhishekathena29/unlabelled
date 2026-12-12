import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A stylised overhead "plate" – a ceramic rim around a tinted dish with an
/// emoji and a scatter of garnish. Stands in for food photography so the app
/// keeps the look of the design without shipping image assets.
class Plate extends StatelessWidget {
  const Plate({super.key, required this.emoji, this.tint = const Color(0xFFE9D9B8), this.size = 120, this.shadow = true});

  final String emoji;
  final Color tint;
  final double size;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(tint);
    final deep = hsl.withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0)).toColor();
    final seed = emoji.codeUnits.fold<int>(0, (a, b) => a + b);

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFF1EEE6), Color(0xFFD9D4C8)],
            stops: [0.72, 0.9, 1],
          ),
          boxShadow: shadow
              ? [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: size * 0.16, offset: Offset(size * 0.03, size * 0.07)),
                ]
              : null,
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [tint, deep], center: const Alignment(-0.25, -0.3), radius: 0.95),
            ),
            child: CustomPaint(
              painter: _GarnishPainter(seed: seed, color: deep),
              child: Center(
                child: Text(emoji, style: TextStyle(fontSize: size * 0.36, height: 1)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GarnishPainter extends CustomPainter {
  _GarnishPainter({required this.seed, required this.color});
  final int seed;
  final Color color;

  static const _palette = [Color(0xFF5E9E45), Color(0xFF8CC26D), Color(0xFFF4EBD3), Color(0xFFB8423A)];

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    for (var i = 0; i < 16; i++) {
      final angle = rnd.nextDouble() * math.pi * 2;
      final dist = r * (0.5 + rnd.nextDouble() * 0.38);
      final p = c + Offset(math.cos(angle) * dist, math.sin(angle) * dist);
      final paint = Paint()..color = _palette[rnd.nextInt(_palette.length)].withValues(alpha: 0.85);
      if (rnd.nextBool()) {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 0.16, height: r * 0.07), paint);
        canvas.restore();
      } else {
        canvas.drawCircle(p, r * 0.035, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GarnishPainter old) => old.seed != seed || old.color != color;
}
