import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_bg_spec.dart';

class IntroBackgroundPainter extends CustomPainter {
  IntroBackgroundPainter({
    required this.index,
    required this.viewportSize,
    required this.ticker,
    required this.mouse,
    required this.bgOffset,
    required this.reduceMotion,
  }) : repaint = Listenable.merge([ticker, mouse]),
       _largeGlow = _radial(viewportSize, 62, introHsl(.34, introBackgroundHues[index], .50, .38), .62),
       _secondGlow = _radial(viewportSize, 62, introHsl(.26, introBackgroundHues[index] + 35, .55, .34), .62),
       _spot = _radial(viewportSize, 42, introHsl(.13, introBackgroundHues[index], .55, .62), .60),
       _veins = _createVeins(),
       _number = _createNumber(index, viewportSize, introBackgroundHues[index]),
       _sweep = _createSweep(introBackgroundHues[index]),
       super(repaint: Listenable.merge([ticker, mouse]));

  final int index;
  final Size viewportSize;
  final Animation<double> ticker;
  final ValueListenable<Offset> mouse;
  final Offset bgOffset;
  final bool reduceMotion;
  @override
  final Listenable repaint;
  final Shader _largeGlow;
  final Shader _secondGlow;
  final Shader _spot;
  final List<Path> _veins;
  final TextPainter _number;
  final Shader _sweep;

  static Shader _radial(Size size, double diameter, Color color, double fadeAt) {
    final extent = math.max(size.width, size.height) * 1.5;
    final radius = extent * diameter / 100;
    return RadialGradient(
      colors: [color, color.withValues(alpha: 0), color.withValues(alpha: 0)],
      stops: [0, fadeAt, 1],
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
  }

  static List<Path> _createVeins() => [
    Path()..moveTo(-50, 480)..cubicTo(200, 380, 300, 520, 520, 300)..cubicTo(680, 140, 860, 220, 1050, 80),
    Path()..moveTo(-50, 560)..cubicTo(150, 500, 360, 560, 560, 420)..cubicTo(720, 300, 900, 380, 1050, 260),
    Path()..moveTo(200, -50)..cubicTo(260, 120, 420, 160, 480, 320)..cubicTo(540, 480, 720, 420, 760, 650),
  ];

  static TextPainter _createNumber(int index, Size size, double hue) {
    final painter = TextPainter(
      text: TextSpan(text: (index + 1).toString().padLeft(2, '0'),
        style: TextStyle(fontFamily: 'Plex', fontWeight: FontWeight.w600,
          fontSize: math.max(size.width, size.height) * .48,
          foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 1
            ..color = introHsl(.09, hue, .30, .75))),
      textDirection: TextDirection.ltr,
      textHeightBehavior: const TextHeightBehavior(applyHeightToFirstAscent: false),
    )..layout();
    return painter;
  }

  static Shader _createSweep(double hue) => const LinearGradient(
    begin: Alignment(-1, -.2), end: Alignment(1, .2),
    colors: [Colors.transparent, Colors.white, Colors.transparent],
    stops: [0, .5, 1],
  ).createShader(const Rect.fromLTWH(0, 0, 1, 1));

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
    final mx = reduceMotion || mobile ? 0.0 : mouse.value.dx;
    final my = reduceMotion || mobile ? 0.0 : mouse.value.dy;
    final seconds = reduceMotion ? 0.0 : ticker.value * 60;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(-size.width * .25 + bgOffset.dx - mx * 22,
        -size.height * .25 + bgOffset.dy - my * 22);
    _paintFloor(canvas, expanded);
    _paintGlows(canvas, expanded, seconds, mobile);
    _paintSpot(canvas, expanded, mx, my);
    _paintVeins(canvas, expanded, seconds, mobile);
    _paintNumber(canvas, expanded, seconds);
    _paintDust(canvas, expanded, seconds, mobile);
    if (index == 4 && !reduceMotion && !mobile) _paintSweep(canvas, expanded, seconds);
    canvas.restore();
  }

  void _paintFloor(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = introFloorColors[index]);
  }

  void _paintGlows(Canvas canvas, Size size, double seconds, bool mobile) {
    final diameter = math.max(size.width, size.height) * (mobile ? .31 : .62);
    final a = reduceMotion ? 0.0 : _wave(seconds, 19);
    final b = reduceMotion ? 0.0 : _wave(seconds, 25, reverse: true);
    _drawGlow(canvas, _largeGlow, Offset(size.width * (.08 - .06 * (1 - a)),
      size.height * (.04 - .04 * (1 - a))), diameter * (.92 + .20 * a));
    _drawGlow(canvas, _secondGlow, Offset(size.width * (.98 - .08 * (1 - b)),
      size.height * (1 - .06 * (1 - b))), diameter * (.92 + .20 * b));
  }

  void _drawGlow(Canvas canvas, Shader shader, Offset center, double radius) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(radius / (math.max(viewportSize.width, viewportSize.height) * .93));
    canvas.drawCircle(Offset.zero, math.max(viewportSize.width, viewportSize.height) * .93,
      Paint()..shader = shader);
    canvas.restore();
  }

  void _paintSpot(Canvas canvas, Size size, double mx, double my) {
    final center = Offset(size.width * (.5 + mx * .18), size.height * (.5 + my * .18));
    canvas.drawCircle(center, math.max(size.width, size.height) * .63,
      Paint()..shader = _spot);
  }

  void _paintVeins(Canvas canvas, Size size, double seconds, bool mobile) {
    canvas.save();
    canvas.scale(size.width / 1000, size.height / 600);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = introHsl(.20, introBackgroundHues[index], .35, .68);
    final paths = mobile ? [_veins[0], _veins[2]] : _veins;
    final durations = [16.0, 21.0, 25.0];
    final delays = [0.0, 5.0, 9.0];
    for (var i = 0; i < paths.length; i++) {
      final sourceIndex = mobile && i == 1 ? 2 : i;
      final metrics = paths[sourceIndex].computeMetrics().toList();
      for (final metric in metrics) {
        final progress = _veinProgress(seconds, durations[sourceIndex], delays[sourceIndex]);
        canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
      }
    }
    canvas.restore();
  }

  void _paintNumber(Canvas canvas, Size size, double seconds) {
    final wave = reduceMotion ? 0.0 : _wave(seconds, 22);
    final dy = -size.height * .04 * wave;
    final angle = (-2 + 4 * wave) * math.pi / 180;
    final right = introNumberOnRight(index);
    final x = right ? size.width * .92 - _number.width : size.width * .08;
    canvas.save();
    canvas.translate(x + _number.width / 2, size.height * .96 + dy);
    canvas.rotate(angle);
    _number.paint(canvas, Offset(-_number.width / 2, -_number.height));
    canvas.restore();
  }

  void _paintDust(Canvas canvas, Size size, double seconds, bool mobile) {
    if (reduceMotion) return;
    final count = mobile ? 10 : 18;
    final paint = Paint()..color = introHsl(.55, introBackgroundHues[index], .40, .82);
    for (var k = 0; k < count; k++) {
      final duration = (6 + k % 7).toDouble();
      final phase = ((seconds + k * .7) / duration) % 1;
      final origin = introDustOrigin(k, size);
      final x = origin.dx + size.width * .04 * phase;
      final y = origin.dy + size.height * (.06 - .40 * phase);
      final opacity = phase < .2 ? phase / .2 * .7 : (1 - phase) / .8 * .7;
      canvas.drawCircle(Offset(x, y), (2 + k % 3).toDouble() / 2,
        Paint()..color = paint.color.withValues(alpha: opacity));
    }
  }

  void _paintSweep(Canvas canvas, Size size, double seconds) {
    final progress = _wave(seconds, 5.5);
    final left = size.width * (-.4 + 1.6 * progress);
    final rect = Rect.fromLTWH(left, 0, size.width * .3, size.height);
    final shader = LinearGradient(
      begin: const Alignment(-1, -.2), end: const Alignment(1, .2),
      colors: [Colors.transparent, introHsl(.16, introBackgroundHues[index], .60, .72), Colors.transparent],
    ).createShader(rect);
    canvas.drawRect(rect, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant IntroBackgroundPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.bgOffset != bgOffset ||
      oldDelegate.reduceMotion != reduceMotion || oldDelegate.viewportSize != viewportSize;
}
