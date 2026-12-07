import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';

void main() {
  const viewports = <(double, double)>[
    (1920, 1080),
    (2560, 1440),
    (1366, 768),
    (1024, 768),
    (800, 600),
  ];

  test('desktop cards never overlap after rotation at target viewports', () {
    for (final viewport in viewports) {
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
        final rotatedHeight = layout.cardHeight * math.cos(angle).abs() +
            layout.cardWidth * math.sin(angle).abs();
        final center = layout.centers[index];
        bounds.add((
          left: center.x - rotatedWidth / 2,
          top: center.y - rotatedHeight / 2,
          right: center.x + rotatedWidth / 2,
          bottom: center.y + rotatedHeight / 2,
        ));
      }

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
            reason: 'Cards $first and $second overlap at ${width.toInt()}x${viewport.$2.toInt()}',
          );
        }
      }
    }
  });

  test('desktop layout is deterministic for identical inputs', () {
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
    expect(first.centers.map((point) => (point.x, point.y)).toList(),
        second.centers.map((point) => (point.x, point.y)).toList());
  });

  test('mobile camera follows the alternating cards from first to last', () {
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
  });

  test('reduced-motion mobile layout stays inside the viewport width', () {
    final layout = mobileStaticWorksLayout(
      count: 16,
      windowWidth: 390,
    );
    for (final center in layout.centers) {
      expect(center.x - layout.cardWidth / 2, greaterThanOrEqualTo(0));
      expect(center.x + layout.cardWidth / 2, lessThanOrEqualTo(390));
    }
  });

}
