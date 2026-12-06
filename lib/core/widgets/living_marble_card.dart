import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

/// Base card: Carrara for light theme, Galaxy for dark theme.
class LivingMarbleCard extends StatefulWidget {
  const LivingMarbleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius = 20,
    this.maxTilt = .035,
    this.quality = 640,
    this.seed = 11,
    this.scale = 3.0,
    this.warp = 2.4,
    this.veinStrength = 1.0,
    this.gloss = 1.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius, maxTilt, scale, warp, veinStrength, gloss;
  final int quality, seed;

  @override
  State<LivingMarbleCard> createState() => _LivingMarbleCardState();
}

class _LivingMarbleCardState extends State<LivingMarbleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  Offset _pointer = Offset.zero;
  bool _hovered = false;
  ui.Image? _carraraImage;
  String? _imageKey;
  int _job = 0;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    _carraraImage?.dispose();
    super.dispose();
  }

  Future<void> _ensureCarrara(Size size) async {
    if (size.width <= 0 || size.height <= 0) return;
    final w = math.min(widget.quality, (size.width * .8).round()).clamp(120, 2000);
    final h = (w * size.height / size.width).round().clamp(90, 2000);
    final key = [w, h, widget.seed, widget.scale, widget.warp, widget.veinStrength].join('|');
    if (key == _imageKey) return;
    _imageKey = key;
    final job = ++_job;
    final pixels = await compute(_renderCarrara, <num>[
      w, h, widget.seed, widget.scale, widget.warp, widget.veinStrength,
    ]);
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(pixels, w, h, ui.PixelFormat.rgba8888, completer.complete);
    final image = await completer.future;
    if (!mounted || job != _job) {
      image.dispose();
      return;
    }
    setState(() {
      _carraraImage?.dispose();
      _carraraImage = image;
    });
  }

  void _updatePointer(Offset point, Size size) {
    if (size.isEmpty) return;
    setState(() {
      _hovered = true;
      _pointer = Offset(
        ((point.dx / size.width) - .5) * 2,
        ((point.dy / size.height) - .5) * 2,
      );
    });
  }

  void _resetPointer() => setState(() {
        _hovered = false;
        _pointer = Offset.zero;
      });

  @override
  Widget build(BuildContext context) {
    final isDark = context.palette.isDark;
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      if (!isDark) _ensureCarrara(size);

      return MouseRegion(
        onHover: reduceMotion ? null : (e) => _updatePointer(e.localPosition, size),
        onExit: (_) => _resetPointer(),
        child: Listener(
          onPointerDown: (e) {
            if (!reduceMotion) _updatePointer(e.localPosition, size);
          },
          onPointerMove: (e) {
            if (!reduceMotion && e.down) _updatePointer(e.localPosition, size);
          },
          onPointerUp: (_) => _resetPointer(),
          child: AnimatedBuilder(
            animation: _motion,
            builder: (context, _) {
              final phase = reduceMotion ? 0.0 : _motion.value * math.pi * 2;
              final rx = reduceMotion ? 0.0 : -_pointer.dy * widget.maxTilt + math.sin(phase) * .006;
              final ry = reduceMotion ? 0.0 : _pointer.dx * widget.maxTilt + math.cos(phase * .72) * .006;
              final floatY = reduceMotion ? 0.0 : math.sin(phase) * 1.8;
              final light = Offset(
                .5 + .35 * math.sin(phase * 1.65),
                .4 + .25 * math.sin(phase * 2.28 + 1),
              );

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0015)
                  ..rotateX(rx)
                  ..rotateY(ry)
                  ..translate(0.0, floatY),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? .30 : .13),
                        blurRadius: _hovered ? 36 : 25,
                        offset: Offset(0, _hovered ? 19 : 13),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: isDark
                              ? _GalaxySurface(phase: phase, hovered: _hovered, pointer: _pointer)
                              : CustomPaint(painter: _CarraraPainter(_carraraImage, light, widget.gloss)),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: .15)
                                      : const Color(0xFF817B70).withValues(alpha: .18),
                                ),
                                borderRadius: BorderRadius.circular(widget.borderRadius),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: isDark ? .08 : .18),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: isDark ? .12 : .025),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(padding: widget.padding, child: widget.child),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
  }
}

// Carrara procedural texture (computed off the UI isolate).
double _hash(int x, int y, int s) {
  var n = (x * 374761393 + y * 668265263 + s * 144269) & 0x7fffffff;
  n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
  n ^= n >> 16;
  return (n & 0x7fffffff) / 0x7fffffff;
}

double _noise(double x, double y, int s) {
  final xi = x.floor(), yi = y.floor();
  final fx = x - xi, fy = y - yi;
  final u = fx * fx * (3 - 2 * fx), v = fy * fy * (3 - 2 * fy);
  final a = _hash(xi, yi, s), b = _hash(xi + 1, yi, s);
  final c = _hash(xi, yi + 1, s), d = _hash(xi + 1, yi + 1, s);
  final top = a + (b - a) * u;
  return top + ((c + (d - c) * u) - top) * v;
}

double _fbm(double x, double y, int s, int oct) {
  var sum = 0.0, amp = .5, total = 0.0;
  for (var i = 0; i < oct; i++) {
    sum += amp * _noise(x, y, s + i * 17);
    total += amp;
    x *= 2.03;
    y *= 2.03;
    amp *= .5;
  }
  return sum / total;
}

double _smooth(double a, double b, double x) {
  final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double _mix(double a, double b, double t) => a + (b - a) * t;

double _turb(double x, double y, int s, int oct) {
  var sum = 0.0, amp = .5, total = 0.0;
  for (var i = 0; i < oct; i++) {
    sum += amp * (_noise(x, y, s + i * 17) - .5).abs() * 2;
    total += amp;
    x *= 2.03;
    y *= 2.03;
    amp *= .5;
  }
  return sum / total;
}

(double, double) _vein(double px, double py, double ang, double freq,
    double warp, int seed, double wid, double twist) {
  final d = px * math.cos(ang) + py * math.sin(ang);
  final t = d * freq + warp * _fbm(px * .9 + seed, py * .9, seed, 4) +
      twist * _turb(px * 2.4, py * 2.4, seed + 3, 4);
  final v = math.sin(t * math.pi).abs();
  final m = _smooth(.25, .65, _fbm(px * .9 + seed * 3, py * .9, seed + 9, 3));
  final wd = wid * (.4 + 1.2 * m);
  return ((1 - _smooth(0, wd, v)) * m, (1 - _smooth(0, wd * 5, v)) * m);
}

Uint8List _renderCarrara(List<num> args) {
  final w = args[0].toInt(), h = args[1].toInt(), s = args[2].toInt();
  final scale = args[3].toDouble(), warp = args[4].toDouble() / 2.4;
  final strength = args[5].toDouble();
  final out = Uint8List(w * h * 4);
  final rnd = math.Random(s);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final px = x / w * scale, py = y / h * scale;
      final (l1, h1) = _vein(px, py, .62, 1, 2 * warp, s, .06, .35);
      final (l2, h2) = _vein(px, py, .95, 1.7, 1.5 * warp, s + 5, .035, .45);
      final cloud = _smooth(.35, .65, _fbm(px * 2, py * 2, s + 3, 4)) * .6;
      final k = ((l1 * .95 + h1 * .22 + l2 * .55 + h2 * .08) * strength).clamp(0.0, 1.0);
      final t = l1.clamp(0.0, 1.0);
      final r = _mix(_mix(244, 221, cloud), _mix(176, 104, t), k);
      final g = _mix(_mix(243, 220, cloud), _mix(178, 108, t), k);
      final b = _mix(_mix(240, 217, cloud), _mix(181, 112, t), k);
      final grain = (rnd.nextDouble() - .5) * 3;
      final i = (y * w + x) * 4;
      out[i] = (r + grain).clamp(0, 255).toInt();
      out[i + 1] = (g + grain).clamp(0, 255).toInt();
      out[i + 2] = (b + grain).clamp(0, 255).toInt();
      out[i + 3] = 255;
    }
  }
  return out;
}

class _CarraraPainter extends CustomPainter {
  const _CarraraPainter(this.image, this.light, this.gloss);
  final ui.Image? image;
  final Offset light;
  final double gloss;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (image == null) {
      canvas.drawRect(rect, Paint()..color = const Color(0xFFF1F0ED));
    } else {
      canvas.drawImageRect(
        image!,
        Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble()),
        rect,
        Paint()..filterQuality = FilterQuality.high,
      );
    }
    final l = Offset(light.dx * size.width, light.dy * size.height);
    final reach = math.max(size.width, size.height) * .7;
    canvas.drawRect(rect, Paint()..shader = ui.Gradient.radial(
      size.center(Offset.zero), reach,
      const [Color(0x00000000), Color(0x1A000000)], const [.55, 1],
    ));
    canvas.drawRect(rect, Paint()
      ..blendMode = BlendMode.screen
      ..shader = ui.Gradient.radial(l, reach * .8, [
        Color.fromRGBO(255, 255, 255, .55 * gloss),
        Color.fromRGBO(255, 255, 255, .14 * gloss),
        const Color(0x00FFFFFF),
      ], const [0, .35, 1]));
    canvas.save();
    canvas.translate(l.dx, l.dy);
    canvas.rotate(Offset(-size.height, size.width).direction + math.pi / 2);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: reach * 2, height: 26),
      Paint()
        ..blendMode = BlendMode.screen
        ..color = Color.fromRGBO(255, 255, 255, .07 * gloss)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CarraraPainter old) =>
      old.image != image || old.light != light || old.gloss != gloss;
}

// Galaxy dark-theme texture, with graphite layers, mineral veins and moving light.
class _GalaxySurface extends StatelessWidget {
  const _GalaxySurface({required this.phase, required this.hovered, required this.pointer});
  final double phase;
  final bool hovered;
  final Offset pointer;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _GalaxyPainter(phase, hovered, pointer));
}

class _GalaxyPainter extends CustomPainter {
  const _GalaxyPainter(this.phase, this.hovered, this.pointer);
  final double phase;
  final bool hovered;
  final Offset pointer;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = const LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF050708), Color(0xFF171D20), Color(0xFF090D10), Color(0xFF202629)],
      stops: [0, .36, .7, 1],
    ).createShader(rect));

    final center = Offset(size.width * (.24 + .1 * math.sin(phase)),
        size.height * (.18 + .08 * math.cos(phase * .8)));
    canvas.drawRect(rect, Paint()..shader = RadialGradient(colors: [
      const Color(0xFFB8C7D0).withValues(alpha: .17), Colors.transparent,
    ]).createShader(Rect.fromCircle(center: center, radius: size.longestSide * .8)));

    final random = math.Random(37);
    for (var i = 0; i < 72; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = .35 + random.nextDouble() * 1.15;
      final alpha = .08 + random.nextDouble() * .24;
      canvas.drawCircle(Offset(x + math.sin(phase + i * .71) * 2.5, y), radius,
          Paint()..color = const Color(0xFFDCE8E8).withValues(alpha: alpha));
    }

    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFB9C7C9).withValues(alpha: .14);
    for (var i = 0; i < 4; i++) {
      final path = Path();
      final y = size.height * (.18 + i * .22);
      path.moveTo(-size.width * .1, y);
      for (var step = 0; step <= 24; step++) {
        final x = size.width * step / 24;
        path.lineTo(x, y + math.sin(step * .4 + i * 1.8 + phase * .28) * 9 +
            math.sin(step * .17 + i) * 4);
      }
      canvas.drawPath(path, vein);
    }

    final shineX = size.width * (.12 + .76 * (phase / (math.pi * 2)));
    final shine = Paint()..shader = LinearGradient(colors: [
      Colors.transparent,
      Colors.white.withValues(alpha: .025),
      Colors.white.withValues(alpha: .11),
      Colors.transparent,
    ], stops: const [0, .38, .52, 1]).createShader(
      Rect.fromLTWH(shineX - size.width * .35, 0, size.width * .7, size.height));
    canvas.save();
    canvas.rotate(-.18);
    canvas.drawRect(Rect.fromLTWH(-size.width, -size.height, size.width * 3, size.height * 3), shine);
    canvas.restore();

    if (hovered) {
      canvas.drawRect(rect, Paint()..shader = RadialGradient(colors: [
        Colors.white.withValues(alpha: .12), Colors.transparent,
      ]).createShader(Rect.fromCircle(
        center: Offset(size.width * (.5 + pointer.dx * .32),
            size.height * (.5 + pointer.dy * .32)),
        radius: size.shortestSide * .85)));
    }
  }

  @override
  bool shouldRepaint(covariant _GalaxyPainter old) =>
      old.phase != phase || old.hovered != hovered || old.pointer != pointer;
}
