import 'package:flutter/material.dart';

const introOverlayBackground = Color(0xFF101716);
const introFloorColors = <Color>[
  introOverlayBackground,
  Color(0xFF111B19),
  Color(0xFF1B1813),
  Color(0xFF0E1E19),
  Color(0xFF131B1C),
  Color(0xFF1D1810),
  Color(0xFF0F1D18),
  introOverlayBackground,
];
const introBackgroundHues = <double>[170, 160, 32, 158, 190, 36, 160, 170];

Color introHsl(double alpha, double hue, double saturation, double lightness) =>
    HSLColor.fromAHSL(alpha, hue % 360, saturation, lightness).toColor();

Offset introDustOrigin(int particle, Size size) => Offset(
  ((particle * 53) % 100) / 100 * size.width,
  ((particle * 37) % 100) / 100 * size.height,
);

bool introNumberOnRight(int index) => index.isEven;

Offset introBackgroundOffset({
  required Offset direction,
  required double progress,
  required Size size,
  required bool top,
}) {
  final p = progress.clamp(0.0, 1.0).toDouble();
  final factor = top ? -.20 * (1 - p) : .10 * p;
  return Offset(direction.dx * size.width * factor, direction.dy * size.height * factor);
}
