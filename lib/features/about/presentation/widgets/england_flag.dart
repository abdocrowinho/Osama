import 'dart:math' as math;

import 'package:flutter/material.dart';

class EnglandFlag extends StatefulWidget {
  const EnglandFlag({super.key, required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<EnglandFlag> createState() => _EnglandFlagState();
}

class _EnglandFlagState extends State<EnglandFlag>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncWave();
  }

  @override
  void didUpdateWidget(covariant EnglandFlag oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncWave();
  }

  void _syncWave() {
    if (widget.reduceMotion) {
      _wave.stop();
      _wave.value = 0;
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 60,
        height: 70,
        child: AnimatedBuilder(
          animation: _wave,
          builder: (context, _) => CustomPaint(
            painter: EnglandFlagPainter(
              phase: widget.reduceMotion ? 0 : _wave.value * math.pi * 2,
            ),
          ),
        ),
      );
}

class EnglandFlagPainter extends CustomPainter {
  const EnglandFlagPainter({required this.phase});

  final double phase;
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
    const strips = 24;
    final stripWidth = size.width / strips;
    final bounds = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 1, size.width, 34),
      const Radius.circular(3),
    );
    canvas.save();
    canvas.clipRRect(bounds);
    for (var i = 0; i < strips; i++) {
      final x = i.toDouble() * stripWidth;
      final wave = math.sin(phase + i.toDouble() * .35) * (i.toDouble() * 1.2);
      final rect = Rect.fromLTWH(x, 1 + wave, stripWidth + .6, 34);
      _paintFlagStrip(canvas, rect);
    }
    canvas.restore();
  }

  void _paintFlagStrip(Canvas canvas, Rect rect) {
    canvas.drawRect(rect, Paint()..color = Colors.white);
    if (rect.left <= 30 && rect.right >= 30) {
      canvas.drawRect(
        Rect.fromLTWH(28.2, rect.top, 3.6, rect.height),
        Paint()..color = _red,
      );
    }
    canvas.drawRect(
      Rect.fromCenter(center: rect.center, width: rect.width, height: 4.2),
      Paint()..color = _red,
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, 1, rect.height),
      Paint()..color = Colors.black.withValues(alpha: .09),
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, rect.width, 1.2),
      Paint()..color = Colors.black.withValues(alpha: .07),
    );
  }

  @override
  bool shouldRepaint(covariant EnglandFlagPainter old) => old.phase != phase;
}
