import 'package:flutter/material.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_wall_palette.dart';

class WorksWallBackground extends StatelessWidget {
  const WorksWallBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: const _WallPainter(),
        child: child,
      );
}

class _WallPainter extends CustomPainter {
  const _WallPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    _paintBase(canvas, bounds);
    _paintVignette(canvas, bounds);
    _paintTexture(canvas, size);
  }

  void _paintBase(Canvas canvas, Rect bounds) {
    final shader = const RadialGradient(
      center: Alignment(0, -.12),
      radius: 1.05,
      colors: [WorksWallPalette.center, WorksWallPalette.edge],
    ).createShader(bounds);
    canvas.drawRect(bounds, Paint()..shader = shader);
  }

  void _paintVignette(Canvas canvas, Rect bounds) {
    final shader = const RadialGradient(
      center: Alignment.center,
      radius: .78,
      colors: [Colors.transparent, WorksWallPalette.vignette],
      stops: [.48, 1],
    ).createShader(bounds);
    canvas.drawRect(bounds, Paint()..shader = shader);
  }

  void _paintTexture(Canvas canvas, Size size) {
    final light = Paint()..color = WorksWallPalette.noiseLight;
    final dark = Paint()..color = WorksWallPalette.noiseDark;
    for (var index = 0; index < 420; index++) {
      final x = ((index * 73) % 997) / 997 * size.width;
      final y = ((index * 193) % 991) / 991 * size.height;
      final radius = .35 + (index % 3) * .18;
      canvas.drawCircle(Offset(x, y), radius, index.isEven ? light : dark);
    }
  }

  @override
  bool shouldRepaint(covariant _WallPainter oldDelegate) => false;
}
