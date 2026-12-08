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

  Path _path({bool second = false}) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    if (mobile) {
      // Mobile route runs top to bottom, so the curve bows out to the right,
      // the side the caption words ride on. The second route mirrors it to the
      // left, so the year runs alongside on the left, stop to stop.
      final bow = second ? -30.0 : 30.0;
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
    final c1 = Offset(start.dx + dx * .28, start.dy - lift);
    final c2 = Offset(end.dx - dx * .28, end.dy - lift);
    if (!second) {
      return Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    }

    // The second route is the first one's left half, nudged out into the gap
    // between the cards so it runs alongside on its left, from the mid stop
    // down to the card.
    final a = (start + c1) / 2;
    final b = (c1 + c2) / 2;
    final c = (c2 + end) / 2;
    final d = (a + b) / 2;
    final e = (b + c) / 2;
    final mid = (d + e) / 2;
    const nudge = Offset(24, 84);
    return Path()
      ..moveTo(mid.dx, mid.dy)
      ..cubicTo(
        e.dx + nudge.dx,
        e.dy + nudge.dy,
        c.dx + nudge.dx,
        c.dy + nudge.dy,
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

    final second = _path(second: true).computeMetrics().first;
    _paintTrack(canvas, second);
    _paintStops(canvas, second);
    routeYear.paint(
      canvas,
      second,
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
