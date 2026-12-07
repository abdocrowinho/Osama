import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'about_cards.dart';

class EnglandJourney extends StatefulWidget {
  const EnglandJourney({
    super.key,
    required this.galalaParagraph,
    required this.paragraph,
  });

  final String galalaParagraph;
  final String paragraph;

  @override
  State<EnglandJourney> createState() => _EnglandJourneyState();
}

class _EnglandJourneyState extends State<EnglandJourney>
    with SingleTickerProviderStateMixin {
  final _routeKey = GlobalKey();
  final _destinationKey = GlobalKey();
  late final AnimationController _controller;
  Offset? _destination;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Layout.reduceMotion(context);
    if (_reduceMotion) _controller.value = 1;
  }

  void _onVisibility(VisibilityInfo info) {
    if (info.visibleFraction < .08) return;
    if (_reduceMotion) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward(from: 0);
    }
  }

  void _measureDestination() {
    final anchor = _destinationKey.currentContext?.findRenderObject();
    final route = _routeKey.currentContext?.findRenderObject();
    if (anchor is! RenderBox || route is! RenderBox) return;
    final point = route.globalToLocal(anchor.localToGlobal(Offset.zero));
    if (_destination == null || (_destination! - point).distance > 1) {
      if (mounted) setState(() => _destination = point);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return VisibilityDetector(
      key: const ValueKey('england-journey-visibility'),
      onVisibilityChanged: _onVisibility,
      child: mobile ? _buildMobile() : _buildDesktop(),
    );
  }

  Widget _buildMobile() => Column(
        children: [
          GalalaAboutCard(paragraph: widget.galalaParagraph),
          const SizedBox(height: 14),
          _ExperienceCount(),
          const SizedBox(height: 2),
          SizedBox(
            height: 100,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) => _routeLayer(
                constraints.biggest,
                const Offset(0, 0),
                mobile: true,
              ),
            ),
          ),
          _destinationCard(mobile: true),
        ],
      );

  Widget _buildDesktop() => SizedBox(
        height: 700,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _measureDestination());
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: _routeLayer(
                    constraints.biggest,
                    Offset(constraints.maxWidth - 340, 460 * .28),
                    mobile: false,
                  ),
                ),
                const Positioned(
                  top: 0,
                  right: 0,
                  width: 340,
                  child: _GalalaDesktopCard(),
                ),
                const Positioned(
                  top: 480,
                  right: 0,
                  child: _ExperienceCount(),
                ),
                Positioned(
                  top: 150,
                  left: 0,
                  width: 340,
                  child: _destinationCard(mobile: false),
                ),
              ],
            );
          },
        ),
      );

  Widget _routeLayer(Size size, Offset start, {required bool mobile}) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDestination());
    return Container(
      key: _routeKey,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: size,
          painter: EnglandRoutePainter(
            start: start,
            end: _destination ?? Offset(size.width * (mobile ? .5 : .25), mobile ? size.height : 150),
            progress: _reduceMotion ? 1 : (_controller.value / .7).clamp(0.0, 1.0),
            mobile: mobile,
            accent: context.palette.brass,
          ),
        ),
      ),
    );
  }

  Widget _destinationCard({required bool mobile}) {
    return AnimatedBuilder(
      animation: _controller,
      child: CalacattaAboutCard(
        paragraph: widget.paragraph,
        anchorKey: _destinationKey,
        flag: _EnglandFlag(
          visible: _reduceMotion || _controller.value >= .8,
          reduceMotion: _reduceMotion,
        ),
      ),
      builder: (context, child) {
        final t = _reduceMotion
            ? 1.0
            : Curves.easeOutCubic.transform(
                ((_controller.value - .62) / .38).clamp(0.0, 1.0),
              );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: _reduceMotion
                ? Offset.zero
                : mobile
                    ? Offset(0, 34 * (1 - t))
                    : Offset(-42 * (1 - t), 0),
            child: child,
          ),
        );
      },
    );
  }
}

class _GalalaDesktopCard extends StatelessWidget {
  const _GalalaDesktopCard();

  @override
  Widget build(BuildContext context) => GalalaAboutCard(
        paragraph: EnglandJourneyParagraphs.galala,
      );
}

class _ExperienceCount extends StatelessWidget {
  const _ExperienceCount();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '46',
            style: TextStyle(
              color: context.palette.brass,
              fontSize: 58,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'عاماً من الخبرة\nفي صناعة الرخام',
            textDirection: TextDirection.rtl,
            style: TextStyle(color: context.palette.muted, fontSize: 14),
          ),
        ],
      );
}

class EnglandJourneyParagraphs {
  static const galala =
      'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.\n\n'
      'أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.\n\n'
      'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.';
}

class EnglandRoutePainter extends CustomPainter {
  const EnglandRoutePainter({
    required this.start,
    required this.end,
    required this.progress,
    required this.mobile,
    required this.accent,
  });

  final Offset start;
  final Offset end;
  final double progress;
  final bool mobile;
  final Color accent;

  Path _path() {
    final dx = end.dx - start.dx;
    final lift = mobile ? 9.0 : 76.0;
    return Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx + dx * .28,
        start.dy - lift,
        end.dx - dx * .28,
        end.dy - lift,
        end.dx,
        end.dy,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final metric = _path().computeMetrics().first;
    _paintTrack(canvas, metric);
    _paintStops(canvas, metric);
    _paintPlane(canvas, metric);
  }

  void _paintTrack(Canvas canvas, PathMetric metric) {
    final pale = Paint()
      ..color = accent.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawPath(metric.extractPath(0, metric.length), pale);
    final length = metric.length * progress.clamp(0.0, 1.0);
    final paint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < length; d += 16) {
      canvas.drawPath(metric.extractPath(d, math.min(d + 9, length)), paint);
    }
  }

  void _paintStops(Canvas canvas, PathMetric metric) {
    for (final fraction in [0.0, .5, 1.0]) {
      final point = metric.getTangentForOffset(metric.length * fraction)!.position;
      final active = progress >= fraction;
      canvas.drawCircle(
        point,
        fraction == 1 ? 6 : 5,
        Paint()..color = active ? accent : Colors.white54,
      );
      canvas.drawCircle(
        point,
        10,
        Paint()..color = accent.withValues(alpha: active ? .2 : .06),
      );
    }
  }

  void _paintPlane(Canvas canvas, PathMetric metric) {
    if (progress <= 0) return;
    final tangent = metric.getTangentForOffset(
      metric.length * (progress * .985).clamp(0.0, 1.0),
    )!;
    final icon = Icons.flight;
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
          fontSize: 36,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    canvas.rotate(tangent.angle + math.pi / 2);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EnglandRoutePainter old) =>
      old.start != start ||
      old.end != end ||
      old.progress != progress ||
      old.mobile != mobile ||
      old.accent != accent;
}

class _EnglandFlag extends StatefulWidget {
  const _EnglandFlag({
    required this.visible,
    required this.reduceMotion,
  });

  final bool visible;
  final bool reduceMotion;

  @override
  State<_EnglandFlag> createState() => _EnglandFlagState();
}

class _EnglandFlagState extends State<_EnglandFlag>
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
  void didUpdateWidget(covariant _EnglandFlag oldWidget) {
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
  Widget build(BuildContext context) {
    final pop = widget.reduceMotion ? 1.0 : (widget.visible ? 1.0 : 0.0);
    return Transform.scale(
      scale: Curves.easeOutBack.transform(pop),
      alignment: Alignment.bottomCenter,
      child: AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => CustomPaint(
          size: const Size(60, 70),
          painter: EnglandFlagPainter(
            phase: widget.reduceMotion ? 0 : _wave.value * math.pi * 2,
          ),
        ),
      ),
    );
  }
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
    final clothWidth = size.width - 4;
    final stripWidth = clothWidth / strips;
    for (var i = 0; i < strips; i++) {
      final x = i * stripWidth;
      final wave = math.sin(phase + i * .35) * (i * 1.2);
      final rect = Rect.fromLTWH(size.width / 2 + x - 1, 1 + wave, stripWidth + .6, 34);
      _paintFlagStrip(canvas, rect, x, stripWidth);
    }
  }

  void _paintFlagStrip(Canvas canvas, Rect rect, double x, double stripWidth) {
    final cloth = RRect.fromRectAndRadius(rect, const Radius.circular(1.5));
    canvas.drawRRect(cloth, Paint()..color = Colors.white);
    final center = rect.left + stripWidth / 2;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(center, rect.center.dy), width: 3.6, height: rect.height),
      Paint()..color = _red,
    );
    canvas.drawRect(
      Rect.fromCenter(center: rect.center, width: rect.width, height: 4.2),
      Paint()..color = _red,
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left, rect.top, 1, rect.height),
      Paint()..color = Colors.black.withValues(alpha: .09),
    );
  }

  @override
  bool shouldRepaint(covariant EnglandFlagPainter old) => old.phase != phase;
}
