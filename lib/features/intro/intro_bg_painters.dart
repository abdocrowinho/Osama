import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/features/intro/intro_bg_spec.dart';

class IntroBackgroundPainter extends CustomPainter {
  IntroBackgroundPainter({
    required this.index,
    required this.viewportSize,
    required this.time,
    required this.mouse,
    required this.bgOffset,
    required this.reduceMotion,
  }) :
       _largeGlow = _radial(viewportSize, 62, introGlowColor(introBackgroundHues[index]), .62),
       _secondGlow = _radial(viewportSize, 62, introSecondGlowColor(introBackgroundHues[index]), .62),
       _spot = _radial(viewportSize, 42, introSpotColor(introBackgroundHues[index]), .60),
       _sweep = _createSweep(viewportSize, introBackgroundHues[index]),
       _veinMetrics = _createVeins().map((path) => path.computeMetrics().toList()).toList(),
       _number = _createNumber(index, viewportSize, introBackgroundHues[index]),
       super(repaint: Listenable.merge([time, mouse, bgOffset]));

  final int index;
  final Size viewportSize;
  final ValueListenable<double> time;
  final ValueListenable<Offset> mouse;
  final ValueListenable<Offset> bgOffset;
  final bool reduceMotion;
  final Shader _largeGlow;
  final Shader _secondGlow;
  final Shader _spot;
  final Shader _sweep;
  final List<List<PathMetric>> _veinMetrics;
  Offset _smoothedMouse = Offset.zero;
  final TextPainter _number;

  static Shader _radial(Size size, double diameter, Color color, double fadeAt) {
    final radius = math.max(size.width, size.height) * diameter / 200;
    return RadialGradient(
      colors: [color, color.withValues(alpha: 0), color.withValues(alpha: 0)],
      stops: [0, fadeAt, 1],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
  }

  static Shader _createSweep(Size size, double hue) => LinearGradient(
    begin: const Alignment(-1, -.2), end: const Alignment(1, .2),
    colors: [Colors.transparent, introSweepColor(hue), Colors.transparent],
  ).createShader(Rect.fromLTWH(0, 0, size.width * 1.5 * .3, size.height * 1.5));

  static List<Path> _createVeins() => [
    Path()..moveTo(-50, 480)..cubicTo(200, 380, 300, 520, 520, 300)..cubicTo(740, 80, 860, 220, 1050, 80),
    Path()..moveTo(-50, 560)..cubicTo(150, 500, 360, 560, 560, 420)..cubicTo(760, 280, 900, 380, 1050, 260),
    Path()..moveTo(200, -50)..cubicTo(260, 120, 420, 160, 480, 320)..cubicTo(540, 480, 720, 420, 760, 650),
  ];

  static TextPainter _createNumber(int index, Size size, double hue) {
    final painter = TextPainter(
      text: TextSpan(text: (index + 1).toString().padLeft(2, '0'),
        style: TextStyle(fontFamily: 'Plex', fontWeight: FontWeight.w600,
          fontSize: math.max(size.width, size.height) * .48,
          height: 1,
          foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 1
            ..color = introNumberColor(hue))),
      textDirection: TextDirection.ltr,
      textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false),
    )..layout();
    return painter;
  }

  double _wave(double seconds, double duration, {bool reverse = false}) =>
      .5 - .5 * math.cos(2 * math.pi * seconds / duration + (reverse ? math.pi : 0));

  double _veinProgress(double seconds, double duration, double delay) {
    if (reduceMotion) return 1;
    return _wave(seconds - delay, duration);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final mobile = size.width < 860;
    final expanded = Size(size.width * 1.5, size.height * 1.5);
    final targetMouse = reduceMotion || mobile ? Offset.zero : mouse.value;
    _smoothedMouse = reduceMotion || mobile
        ? Offset.zero
        : Offset.lerp(_smoothedMouse, targetMouse, .08)!;
    final mx = _smoothedMouse.dx;
    final my = _smoothedMouse.dy;
    final seconds = reduceMotion ? 0.0 : time.value;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(-size.width * .25 + bgOffset.value.dx - mx * 22,
        -size.height * .25 + bgOffset.value.dy - my * 22);
    _paintFloor(canvas, expanded);
    _paintGlows(canvas, expanded, seconds, mobile);
    _paintSpot(canvas, expanded, mx, my);
    _paintVeins(canvas, expanded, seconds, mobile);
    _paintNumber(canvas, expanded, seconds);
    _paintDust(canvas, expanded, seconds, mobile);
    if (index == 4 && !reduceMotion) _paintSweep(canvas, expanded, seconds);
    canvas.restore();
  }

  void _paintFloor(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = introFloorColors[index]);
  }

  void _paintGlows(Canvas canvas, Size size, double seconds, bool mobile) {
    final diameter = math.max(viewportSize.width, viewportSize.height) * (mobile ? .31 : .62);
    final a = reduceMotion ? .5 : _wave(seconds, 19);
    final b = reduceMotion ? .5 : _wave(seconds, 25, reverse: true);
    _drawGlow(canvas, _largeGlow, Offset(size.width * .08 + viewportSize.width * (-.06 + .14 * a),
      size.height * .04 + viewportSize.height * (-.04 + .10 * a)), diameter * .5 * (.92 + .20 * a));
    _drawGlow(canvas, _secondGlow, Offset(size.width * .98 + viewportSize.width * (-.06 + .14 * b),
      size.height + viewportSize.height * (-.04 + .10 * b)), diameter * .5 * (.92 + .20 * b));
  }

  void _drawGlow(Canvas canvas, Shader shader, Offset center, double radius) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius / (math.max(viewportSize.width, viewportSize.height) * .31));
    canvas.drawCircle(Offset.zero, math.max(viewportSize.width, viewportSize.height) * .31,
      Paint()..shader = shader);
    canvas.restore();
  }

  void _paintSpot(Canvas canvas, Size size, double mx, double my) {
    final center = Offset(size.width * (.5 + mx * .12), size.height * (.5 + my * .12));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(Offset.zero, math.max(viewportSize.width, viewportSize.height) * .21,
      Paint()..shader = _spot);
    canvas.restore();
  }

  void _paintVeins(Canvas canvas, Size size, double seconds, bool mobile) {
    canvas.save();
    canvas.scale(size.width / 1000, size.height / 600);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = introVeinColor(introBackgroundHues[index]);
    final sourceIndexes = mobile ? [0, 2] : [0, 1, 2];
    final durations = [16.0, 21.0, 25.0];
    final delays = [0.0, 5.0, 9.0];
    for (final sourceIndex in sourceIndexes) {
      for (final metric in _veinMetrics[sourceIndex]) {
        final progress = _veinProgress(seconds, durations[sourceIndex], delays[sourceIndex]);
        canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
      }
    }
    canvas.restore();
  }

  void _paintNumber(Canvas canvas, Size size, double seconds) {
    final wave = reduceMotion ? .5 : _wave(seconds, 22);
    final dy = -size.height * .04 * wave;
    final angle = (-2 + 4 * wave) * math.pi / 180;
    final right = introNumberOnRight(index);
    final x = right ? size.width * .78 - _number.width : size.width * .22;
    canvas.save();
    canvas.translate(x + _number.width / 2, size.height * .86 + dy);
    canvas.rotate(angle);
    _number.paint(canvas, Offset(-_number.width / 2, -_number.height));
    canvas.restore();
  }

  void _paintDust(Canvas canvas, Size size, double seconds, bool mobile) {
    if (reduceMotion) return;
    final count = mobile ? 10 : 18;
    final paint = Paint();
    for (var k = 0; k < count; k++) {
      final duration = (6 + k % 7).toDouble();
      final phase = ((seconds + k * .7) / duration) % 1;
      final origin = introDustOrigin(k, size);
      final x = origin.dx + size.width * .04 * phase;
      final y = origin.dy + size.height * (.06 - .40 * phase);
      final opacity = phase < .2 ? phase / .2 * .7 : (1 - phase) / .8 * .7;
      canvas.drawCircle(Offset(x, y), (2 + k % 3).toDouble() / 2,
        paint..color = introDustColor(introBackgroundHues[index], opacity));
    }
  }

  void _paintSweep(Canvas canvas, Size size, double seconds) {
    final progress = _wave(seconds, 5.5);
    final left = size.width * (-.4 + 1.6 * progress);
    canvas.save();
    canvas.translate(left, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width * .3, size.height), Paint()..shader = _sweep);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant IntroBackgroundPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.bgOffset != bgOffset ||
      oldDelegate.time != time || oldDelegate.mouse != mouse ||
      oldDelegate.reduceMotion != reduceMotion || oldDelegate.viewportSize != viewportSize;
}
