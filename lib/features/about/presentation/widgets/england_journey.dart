import 'dart:ui' show PathMetric;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'about_cards.dart';

class EnglandJourney extends StatefulWidget {
  const EnglandJourney({super.key, required this.paragraph});
  final String paragraph;

  @override
  State<EnglandJourney> createState() => _EnglandJourneyState();
}

class _EnglandJourneyState extends State<EnglandJourney>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  void _onVisibility(VisibilityInfo info) {
    final visible = info.visibleFraction >= .08;
    if (visible == _visible) return;
    _visible = visible;
    if (visible && !Layout.reduceMotion(context)) {
      _controller.forward(from: 0);
    } else {
      _controller.value = visible ? 1 : 0;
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
    final reduce = Layout.reduceMotion(context);
    return VisibilityDetector(
      key: const ValueKey('england-journey-visibility'),
      onVisibilityChanged: _onVisibility,
      child: Column(
        children: [
          SizedBox(
            height: mobile ? 150 : 180,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: EnglandRoutePainter(
                  progress: reduce ? 1 : (_controller.value / .7).clamp(0.0, 1.0).toDouble(),
                  startX: mobile ? .5 : .75,
                  endX: mobile ? .5 : .25,
                  accent: context.palette.brass,
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            child: Align(
              alignment: mobile ? Alignment.center : AlignmentDirectional.centerEnd,
              child: IndianAboutCard(paragraph: widget.paragraph),
            ),
            builder: (context, child) {
              final progress = reduce ? 1.0 : _controller.value;
              final cardProgress = ((progress - .7) / .3).clamp(0.0, 1.0).toDouble();
              final t = Curves.easeOutCubic.transform(cardProgress);
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: reduce
                      ? Offset.zero
                      : mobile
                          ? Offset(0, 42 * (1 - t))
                          : Offset(-58 * (1 - t), 0),
                  child: child,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class EnglandRoutePainter extends CustomPainter {
  const EnglandRoutePainter({
    required this.progress,
    required this.startX,
    required this.endX,
    required this.accent,
  });

  final double progress;
  final double startX;
  final double endX;
  final Color accent;

  Path _route(Size size) {
    final start = Offset(size.width * startX, 8);
    final end = Offset(size.width * endX, size.height - 8);
    final dx = end.dx - start.dx;
    return Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        start.dx + dx * .12, size.height * .32,
        end.dx - dx * .12, size.height * .28,
        size.width * (startX + endX) / 2, size.height * .5,
      )
      ..cubicTo(
        end.dx + dx * .12, size.height * .72,
        start.dx + dx * .88, size.height * .68,
        end.dx, end.dy,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _route(size);
    final metric = path.computeMetrics().first;
    final visibleLength = metric.length * progress;
    final dashPaint = Paint()
      ..color = accent.withValues(alpha: .8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < visibleLength; d += 13) {
      final segment = metric.extractPath(d, math.min(d + 6, visibleLength).toDouble());
      canvas.drawPath(segment, dashPaint);
    }
    _paintStops(canvas, metric, progress);
    if (progress > 0) _paintPlane(canvas, metric, progress);
  }

  void _paintStops(Canvas canvas, PathMetric metric, double progress) {
    for (final stop in [0.0, .5, 1.0]) {
      final point = metric.getTangentForOffset(metric.length * stop)!.position;
      final lit = progress >= stop;
      canvas.drawCircle(
        point,
        stop == 1 ? 7 : 5,
        Paint()..color = lit ? (stop == 1 ? Colors.green : accent) : Colors.white54,
      );
      canvas.drawCircle(
        point,
        stop == 1 ? 11 : 8,
        Paint()
          ..color = (stop == 1 ? Colors.green : accent)
              .withValues(alpha: lit ? .22 : .06),
      );
    }
  }

  void _paintPlane(Canvas canvas, PathMetric metric, double progress) {
    final tangent = metric.getTangentForOffset(metric.length * progress.clamp(0, 1).toDouble())!;
    canvas.save();
    canvas.translate(tangent.position.dx, tangent.position.dy);
    canvas.rotate(tangent.angle + math.pi / 2);
    final paint = Paint()..color = Colors.white;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 8)),
      Colors.black54,
      3,
      false,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -10)
        ..lineTo(4, 3)
        ..lineTo(0, 1)
        ..lineTo(-4, 3)
        ..close(),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EnglandRoutePainter old) =>
      old.progress != progress ||
      old.startX != startX ||
      old.endX != endX ||
      old.accent != accent;
}
