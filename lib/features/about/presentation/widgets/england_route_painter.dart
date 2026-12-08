import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'england_route_text.dart';

class EnglandRoutePainter extends CustomPainter {
  const EnglandRoutePainter({
    required this.start,
    required this.end,
    required this.progress,
    required this.mobile,
    required this.accent,
    required this.routeText,
    required this.routeYear,
    required this.captionAccent,
    required this.captionInk,
    required this.captionOutline,
  });

  final Offset start;
  final Offset end;
  final double progress;
  final bool mobile;
  final Color accent;
  final EnglandRouteText routeText;
  final EnglandRouteYear routeYear;
  final Color captionAccent;
  final Color captionInk;
  final Color captionOutline;

  Path _path() {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    if (mobile) {
      // Mobile route runs top to bottom, so the curve bows out to the right,
      // the side the caption words ride on.
      const bow = 30.0;
      return Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          start.dx + bow,
          start.dy + dy * .34,
          end.dx + bow,
          end.dy - dy * .34,
          end.dx,
          end.dy,
        );
    }
    const lift = 76.0;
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
    routeText.paint(
      canvas,
      metric,
      progress: progress,
      mobile: mobile,
      accent: captionAccent,
      ink: captionInk,
      outline: captionOutline,
      boundsHeight: size.height,
    );
    _paintPlane(canvas, metric);

    // The year rides the same route as the caption, on the far side of the
    // line, centred on the curve's midpoint.
    routeYear.paint(
      canvas,
      metric,
      progress: progress,
      mobile: mobile,
      color: captionAccent,
      outline: captionOutline,
    );
  }

  void _paintTrack(Canvas canvas, PathMetric metric) {
    final pale = Paint()
      ..color = accent.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawPath(metric.extractPath(0, metric.length), pale);
    final length = metric.length * progress.clamp(0.0, 1.0).toDouble();
    final paint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < length; d += 16) {
      canvas.drawPath(metric.extractPath(d, math.min(d + 9, length).toDouble()), paint);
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
      old.accent != accent ||
      old.routeText != routeText ||
      old.routeYear != routeYear ||
      old.captionAccent != captionAccent ||
      old.captionInk != captionInk ||
      old.captionOutline != captionOutline;
}
