import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';

const _viewports = <(double, double)>[
  (1920, 1080),
  (2560, 1440),
  (1366, 768),
  (1024, 768),
  (800, 600),
];

void main() {
  test('desktop cards never overlap after rotation', _testDesktopNoOverlap);
  test('all desktop cards fit inside the image window', _testDesktopCardsFitWindow);
  test('desktop layout is deterministic', _testDesktopDeterministic);
  test('desktop camera zooms from centered scale to natural scale', _testDesktopCamera);
  test('mobile camera follows the alternating cards', _testMobileCamera);
  test('reduced-motion mobile layout fits viewport', _testReducedMotionMobile);
}

void _testDesktopNoOverlap() {
  for (final viewport in _viewports) {
    final width = viewport.$1;
    final height = viewport.$2 * .69;
    final layout = desktopWorksLayout(
      count: 16,
      windowWidth: width,
      windowHeight: height,
    );
    final bounds = <({double left, double top, double right, double bottom})>[];
    for (var index = 0; index < layout.centers.length; index++) {
      final angle = layout.rotations[index] * math.pi / 180;
      final rotatedWidth = layout.cardWidth * math.cos(angle).abs() +
          layout.cardHeight * math.sin(angle).abs();
      final pinExtent = math.max(
        6.0,
        layout.cardWidth * math.sin(angle).abs() / 2,
      ).toDouble();
      final rotatedHeight = pinExtent +
          layout.cardHeight * math.cos(angle).abs() +
          layout.cardWidth * math.sin(angle).abs() / 2;
      final center = layout.centers[index];
      final top = center.y - layout.cardHeight / 2;
      final boundsCenterX = center.x -
          layout.cardHeight * math.sin(angle) / 2;
      bounds.add((
        left: boundsCenterX - rotatedWidth / 2,
        top: top - pinExtent,
        right: boundsCenterX + rotatedWidth / 2,
        bottom: top + layout.cardHeight * math.cos(angle).abs() +
            layout.cardWidth * math.sin(angle).abs() / 2,
      ));
      expect(
        rotatedHeight,
        lessThanOrEqualTo(height),
        reason: 'Rotated card $index exceeds the image window',
      );
    }
    _expectNoIntersections(bounds, width, height);
  }
}

void _testDesktopCardsFitWindow() {
  for (final viewport in _viewports) {
    final width = viewport.$1;
    final windowHeight = viewport.$2 * .69;
    final layout = desktopWorksLayout(
      count: 16,
      windowWidth: width,
      windowHeight: windowHeight,
    );
    expect(layout.worldHeight, windowHeight);
    for (var index = 0; index < layout.centers.length; index++) {
      final radians = layout.rotations[index].abs() * math.pi / 180;
      final center = layout.centers[index];
      final top = center.y - layout.cardHeight / 2;
      final rotatedWidth = layout.cardWidth * math.cos(radians) +
          layout.cardHeight * math.sin(radians);
      final boundsCenterX = center.x -
          layout.cardHeight * math.sin(layout.rotations[index] * math.pi / 180) / 2;
      final halfWidth = rotatedWidth / 2;
      final topExtent = math.max(
        6.0,
        layout.cardWidth * math.sin(radians) / 2,
      ).toDouble();
      final halfHeight = layout.cardWidth * math.sin(radians) / 2;
      final bounds = (
        left: boundsCenterX - halfWidth,
        right: boundsCenterX + halfWidth,
        top: top - topExtent,
        bottom: top + layout.cardHeight * math.cos(radians) + halfHeight,
      );
      expect(bounds.left, greaterThanOrEqualTo(-.01));
      expect(bounds.right, lessThanOrEqualTo(width + .01));
      expect(bounds.top, greaterThanOrEqualTo(-.01));
      expect(bounds.bottom, lessThanOrEqualTo(windowHeight + .01));
    }
  }
}

void _expectNoIntersections(
  List<({double left, double top, double right, double bottom})> bounds,
  double width,
  double height,
) {
  for (var first = 0; first < bounds.length; first++) {
    for (var second = first + 1; second < bounds.length; second++) {
      final a = bounds[first];
      final b = bounds[second];
      final overlaps = a.left < b.right &&
          a.right > b.left &&
          a.top < b.bottom &&
          a.bottom > b.top;
      expect(
        overlaps,
        isFalse,
        reason: 'Cards $first and $second overlap at '
            '${width.toInt()}x${height.toInt()}',
      );
    }
  }
}

void _testDesktopDeterministic() {
  final first = desktopWorksLayout(
    count: 16,
    windowWidth: 1366,
    windowHeight: 530,
  );
  final second = desktopWorksLayout(
    count: 16,
    windowWidth: 1366,
    windowHeight: 530,
  );
  expect(
    first.centers.map((point) => (point.x, point.y)).toList(),
    second.centers.map((point) => (point.x, point.y)).toList(),
  );
}

void _testDesktopCamera() {
  const width = 1366.0;
  const height = 530.0;
  const worldHeight = height * 1.25;
  final first = desktopWorksCamera(
    progress: 0,
    windowWidth: width,
    windowHeight: height,
    worldWidth: width,
    worldHeight: worldHeight,
  );
  final last = desktopWorksCamera(
    progress: 1,
    windowWidth: width,
    windowHeight: height,
    worldWidth: width,
    worldHeight: worldHeight,
  );
  expect(first.scale, .6);
  expect(first.translateY, (height - worldHeight * .6) / 2);
  expect(last.scale, 1);
  expect(last.translateY, 0);
}

void _testMobileCamera() {
  final layout = mobileWorksLayout(
    count: 16,
    windowWidth: 390,
    windowHeight: 633,
  );
  final first = mobileWorksCamera(
    progress: 0,
    windowWidth: 390,
    windowHeight: 633,
    centers: layout.centers,
  );
  final last = mobileWorksCamera(
    progress: .96,
    windowWidth: 390,
    windowHeight: 633,
    centers: layout.centers,
  );
  expect(first.scale, 1);
  expect(last.scale, 1);
  expect(first.translateX, 195 - layout.centers.first.x);
  expect(last.translateY, 316.5 - layout.centers.last.y);
  for (var index = 1; index < layout.centers.length; index++) {
    expect(layout.centers[index].x, isNot(layout.centers[index - 1].x));
  }
}

void _testReducedMotionMobile() {
  final layout = mobileStaticWorksLayout(
    count: 16,
    windowWidth: 390,
  );
  for (final center in layout.centers) {
    expect(center.x - layout.cardWidth / 2, greaterThanOrEqualTo(0));
    expect(center.x + layout.cardWidth / 2, lessThanOrEqualTo(390));
  }
}