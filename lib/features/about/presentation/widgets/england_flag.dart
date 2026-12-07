import 'package:flutter/material.dart';

class EnglandFlag extends StatelessWidget {
  const EnglandFlag({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 60,
        height: 70,
        child: CustomPaint(painter: EnglandFlagPainter()),
      );
}

class EnglandFlagPainter extends CustomPainter {
  const EnglandFlagPainter();

  static const _red = Color(0xFFD71920);
  static const _wood = Color(0xFF6B4A1F);

  @override
  void paint(Canvas canvas, Size size) {
    _paintPole(canvas, size);
    _paintCloth(canvas, size);
  }

  void _paintPole(Canvas canvas, Size size) {
    final paint = Paint()..color = _wood;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 - 1.2, 29, 2.4, 41),
        const Radius.circular(1),
      ),
      paint,
    );
    canvas.drawCircle(Offset(size.width / 2, 29), 2, paint);
  }

  void _paintCloth(Canvas canvas, Size size) {
    final bounds = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 1, size.width, 34),
      const Radius.circular(3),
    );
    canvas.save();
    canvas.clipRRect(bounds);
    canvas.drawRRect(bounds, Paint()..color = Colors.white);
    canvas.drawRect(
      Rect.fromLTWH(size.width * .44, 1, size.width * .12, 34),
      Paint()..color = _red,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 15.5, size.width, 4.2),
      Paint()..color = _red,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 1, size.width, 1.2),
      Paint()..color = Colors.black.withValues(alpha: .07),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EnglandFlagPainter old) => false;
}
