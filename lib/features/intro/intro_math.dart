import 'dart:math' as math;
import 'package:flutter/material.dart';

const introBackground = Color(0xFF0C0B0A);
const introText = Color(0xFFF3ECE1);
const introGold = Color(0xFFC9A96A);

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

class IntroPhase {
  const IntroPhase({required this.enter, required this.exit});

  factory IntroPhase.fromProgress(double progress) {
    final u = clamp01(progress);
    return IntroPhase(
      enter: easeInOutCubic(clamp01(u / .28)),
      exit: easeInOutCubic(clamp01((u - .72) / .28)),
    );
  }

  final double enter;
  final double exit;

  double get opacity => enter * (1 - exit);
}
