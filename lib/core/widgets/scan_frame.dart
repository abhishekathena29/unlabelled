import 'package:flutter/material.dart';

/// Four rounded corner brackets, the visual cue for "scan here".
class ScanFrame extends StatelessWidget {
  const ScanFrame({super.key, this.color = Colors.white, this.strokeWidth = 4, this.length = 36, this.child});
  final Color color;
  final double strokeWidth;
  final double length;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _CornerPainter(color, strokeWidth, length),
      child: child,
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter(this.color, this.width, this.length);
  final Color color;
  final double width;
  final double length;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const r = 14.0;
    final w = size.width, h = size.height, l = length;

    void corner(Path path) => canvas.drawPath(path, p);

    corner(Path()
      ..moveTo(0, l)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(l, 0));
    corner(Path()
      ..moveTo(w - l, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, l));
    corner(Path()
      ..moveTo(w, h - l)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(w - l, h));
    corner(Path()
      ..moveTo(l, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, h - l));
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color || old.width != width;
}
