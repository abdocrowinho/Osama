import 'dart:math' as math;
import 'package:flutter/material.dart';

const introBackground = Color(0xFF0B0B0B);
const introText = Color(0xFFF5F5F5);
const introGold = Color(0xFFE8E8E8);

int introImageCacheWidth(Size size, double devicePixelRatio) {
  final logicalWidth = size.width < 860
      ? size.width * .86
      : math.max(size.height * .585, size.width * .42);
  return math.max(1, (logicalWidth * devicePixelRatio).round()).toInt();
}

double clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

double easeInOutCubic(double value) {
  final t = clamp01(value);
  return t < .5
      ? 4 * t * t * t
      : (1 - math.pow(-2 * t + 2, 3) / 2).toDouble();
}

double easeOutCubic(double value) =>
    1 - math.pow(1 - clamp01(value), 3).toDouble();
