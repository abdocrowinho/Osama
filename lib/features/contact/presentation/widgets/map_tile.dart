// A small stylised map: quiet streets, one brass pin. Taps through to the map.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

class MapTile extends StatelessWidget {
  const MapTile({super.key, this.height = 58});

  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _MapPainter(
            street: palette.muted.withValues(alpha: 0.28),
            block: palette.brass.withValues(alpha: 0.07),
            pin: palette.brass,
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.street,
    required this.block,
    required this.pin,
  });

  final Color street;
  final Color block;
  final Color pin;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = block);
    final line = Paint()
      ..color = street
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final y in [h * 0.28, h * 0.62, h * 0.9]) {
      canvas.drawLine(Offset(0, y), Offset(w, y), line);
    }
    for (final x in [w * 0.18, w * 0.44, w * 0.72, w * 0.92]) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), line);
    }
    final diagonal = Path()
      ..moveTo(w * 0.05, h)
      ..lineTo(w * 0.5, h * 0.1);
    canvas.drawPath(diagonal, line);

    final pinCenter = Offset(w * 0.44, h * 0.46);
    canvas.drawCircle(
      pinCenter,
      11,
      Paint()..color = pin.withValues(alpha: 0.16),
    );
    final head = Path()
      ..moveTo(pinCenter.dx, pinCenter.dy + 7)
      ..lineTo(pinCenter.dx - 5, pinCenter.dy - 1)
      ..arcToPoint(
        Offset(pinCenter.dx + 5, pinCenter.dy - 1),
        radius: const Radius.circular(5),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(head, Paint()..color = pin);
    canvas.drawCircle(
      pinCenter.translate(0, -3),
      1.8,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.save();
    canvas.rotate(math.pi / 6);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.pin != pin || oldDelegate.street != street;
}
