import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Text with a hand-drawn highlighter stroke under its lower half – the green
/// underline motif used for key words ("your door", prices, section titles).
class MarkerText extends StatelessWidget {
  const MarkerText(this.text, {super.key, this.style, this.color = AppColors.marker, this.textAlign});

  final String text;
  final TextStyle? style;
  final Color color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MarkerPainter(color),
      child: Text(text, style: style, textAlign: textAlign),
    );
  }
}

class _MarkerPainter extends CustomPainter {
  _MarkerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final h = (size.height * 0.26).clamp(3.0, 12.0);
    final top = size.height - h - size.height * 0.04;
    final path = Path()
      ..moveTo(-1, top + h * 0.35)
      ..quadraticBezierTo(size.width * 0.5, top - h * 0.15, size.width + 2, top + h * 0.1)
      ..lineTo(size.width + 1, top + h)
      ..quadraticBezierTo(size.width * 0.5, top + h * 0.85, -2, top + h * 1.05)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.75));
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.color != color;
}

/// A headline where only part of the sentence carries the marker stroke,
/// e.g. `MarkedLine(lead: 'For ', marked: 'the sauce')`.
class MarkedLine extends StatelessWidget {
  const MarkedLine({super.key, this.lead = '', required this.marked, this.tail = '', this.style, this.textAlign = TextAlign.start});

  final String lead;
  final String marked;
  final String tail;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final s = style ?? DefaultTextStyle.of(context).style;
    return Text.rich(
      TextSpan(
        style: s,
        children: [
          if (lead.isNotEmpty) TextSpan(text: lead),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: MarkerText(marked, style: s),
          ),
          if (tail.isNotEmpty) TextSpan(text: tail),
        ],
      ),
      textAlign: textAlign,
    );
  }
}
