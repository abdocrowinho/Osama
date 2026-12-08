import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'works_layout.dart';

const workThreadColors = <Color>[
  Color(0xFFEF6F6C),
  Color(0xFF5AA9E6),
  Color(0xFF7BD389),
  Color(0xFFB388EB),
  Color(0xFF4DD0C4),
];

class WorksThreadsPainter extends CustomPainter {
  WorksThreadsPainter({
    required this.layout,
    required this.progress,
    required this.mobile,
  }) : super(repaint: progress);

  final WorksLayoutResult layout;
  final ValueListenable<double> progress;
  final bool mobile;

  @override
  void paint(Canvas canvas, Size size) {
    if (layout.centers.length < 2) return;
    final p = clamp01(progress.value);
    final q = mobile
        ? _mobileThreadProgress(p)
        : clamp01(p / .8) * (layout.centers.length - 1);
    for (var index = 0; index < layout.centers.length - 1; index++) {
      _paintThread(canvas, index, clamp01(q - index));
    }
  }

  double _mobileThreadProgress(double progressValue) {
    final t = clamp01(progressValue / .96) * (layout.centers.length - 1);
    return t + .9;
  }

  void _paintThread(Canvas canvas, int index, double amount) {
    if (amount <= 0) return;
    final first = layout.centers[index];
    final second = layout.centers[index + 1];
    final start = Offset(first.x, first.y - layout.heightAt(index) / 2 + 3);
    final end = Offset(second.x, second.y - layout.heightAt(index + 1) / 2 + 3);
    final distance = (end - start).distance;
    final control = Offset(
      (start.dx + end.dx) / 2,
      (start.dy + end.dy) / 2 + distance * .16 + 10,
    );
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    final metric = path.computeMetrics().first;
    final visible = metric.extractPath(0, metric.length * amount);
    final paint = Paint()
      ..color = workThreadColors[index % workThreadColors.length]
          .withValues(alpha: .6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(visible, paint);
  }

  @override
  bool shouldRepaint(covariant WorksThreadsPainter oldDelegate) =>
      oldDelegate.layout != layout || oldDelegate.mobile != mobile;
}
