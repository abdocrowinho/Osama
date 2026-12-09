import 'package:flutter/material.dart';

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter({required this.color, required this.dotColor});

  final Color color;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 240, size.height / 312);
    final letter = Path()
      ..moveTo(40, 60)..lineTo(200, 60)..lineTo(200, 100)
      ..lineTo(80, 100)..lineTo(80, 140)..lineTo(160, 140)
      ..lineTo(160, 180)..lineTo(40, 180)..lineTo(40, 260)
      ..lineTo(240, 260)..lineTo(240, 300)..lineTo(0, 300)
      ..lineTo(0, 140)..lineTo(40, 140)..close();
    final dot = Path()
      ..moveTo(120, 0)..lineTo(146, 26)..lineTo(120, 52)
      ..lineTo(94, 26)..close();
    canvas.drawPath(letter, Paint()..color = color);
    canvas.drawPath(dot, Paint()..color = dotColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BrandMarkPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dotColor != dotColor;
}
