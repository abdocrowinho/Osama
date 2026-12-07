import 'dart:math' as math;
import 'package:flutter/material.dart';

const introDirections = <Offset>[
  Offset.zero, Offset(1, 0), Offset(0, 1), Offset(-1, 0),
  Offset(0, 1), Offset(1, 0), Offset(0, -1), Offset(-1, 0),
];
const introSlideColors = <Color>[
  Color(0xFF0C0B0A), Color(0xFF0D0D0F), Color(0xFF18130F), Color(0xFF0D1A15),
  Color(0xFF121416), Color(0xFF1B130A), Color(0xFF0F1814), Color(0xFF0C0B0A),
];

double ease(double t) {
  final v = t.clamp(0.0, 1.0).toDouble();
  return v < .5 ? 4 * v * v * v : (1 - math.pow(-2 * v + 2, 3) / 2).toDouble();
}

class IntroPose {
  const IntroPose({required this.topOffset, required this.underOffset, required this.scale, required this.shade, required this.rotateX, required this.rotateY, required this.shadowOffset, required this.bgOffsetTop, required this.bgOffsetUnder});
  final Offset topOffset;
  final Offset underOffset;
  final double scale, shade, rotateX, rotateY;
  final Offset shadowOffset;
  final Offset bgOffsetTop;
  final Offset bgOffsetUnder;
}

IntroPose introPose({required int incoming, required double progress, required Size size, required bool forward}) {
  final p = progress.clamp(0.0, 1.0).toDouble();
  final d = introDirections[incoming];
  return IntroPose(
    topOffset: Offset(d.dx * (1 - p) * size.width, d.dy * (1 - p) * size.height),
    underOffset: Offset(-d.dx * p * size.width * .24, -d.dy * p * size.height * .24),
    scale: 1 - .07 * p,
    shade: .62 * p,
    rotateX: d.dy * (1 - p) * 6 * math.pi / 180,
    rotateY: -d.dx * (1 - p) * 7 * math.pi / 180,
    shadowOffset: Offset(-d.dx * 40, -d.dy * 40),
    bgOffsetTop: Offset(-d.dx * (1 - p) * size.width * .20, -d.dy * (1 - p) * size.height * .20),
    bgOffsetUnder: Offset(d.dx * p * size.width * .10, d.dy * p * size.height * .10),
  );
}
