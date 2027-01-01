import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

class MarbleBackground extends StatelessWidget {
  const MarbleBackground({
    super.key,
    required this.child,
    this.alternate = false,
  });

  final Widget child;
  final bool alternate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fill = alternate ? palette.surface : palette.background;
    final vein = palette.isDark
        ? Colors.white.withValues(alpha: .07)
        : Colors.black.withValues(alpha: .065);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _MarbleVeinPainter(fill: fill, vein: vein),
        child: child,
      ),
    );
  }
}

class _MarbleVeinPainter extends CustomPainter {
  _MarbleVeinPainter({required this.fill, required this.vein});

  final Color fill;
  final Color vein;

  static final _veins = <({Path path, double width})>[
    (path: parseSvgPathData('M-20 90C120 130 190 60 300 150S470 300 620 270'), width: 1.4),
    (path: parseSvgPathData('M300 150C330 230 290 300 350 380S390 520 330 620'), width: .9),
    (path: parseSvgPathData('M180 95C230 40 330 60 380 -20'), width: .6),
    (path: parseSvgPathData('M620 430C520 440 470 520 360 500S150 560 60 500S-20 470 -20 470'), width: 1.1),
    (path: parseSvgPathData('M470 280C500 340 570 360 620 350'), width: .5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    final scale = (size.width / 600).clamp(0.0, double.infinity) >
            (size.height / 600)
        ? size.width / 600
        : size.height / 600;
    final dx = (size.width - 600 * scale) / 2;
    final dy = (size.height - 600 * scale) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    final paint = Paint()
      ..color = vein
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final item in _veins) {
      paint.strokeWidth = item.width;
      canvas.drawPath(item.path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarbleVeinPainter oldDelegate) =>
      oldDelegate.fill != fill || oldDelegate.vein != vein;
}
