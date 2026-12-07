import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/intro/intro_bg_spec.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';

void main() {
  group('intro background spec', () {
    test('HSL conversion wraps hue and preserves alpha', () {
      expect(introHsl(.5, 360, .5, .5), introHsl(.5, 0, .5, .5));
      expect(introHsl(0, -30, 1, .5).alpha, 0);
      expect(introHsl(1, 720, 0, .5), const Color(0xFF808080));
    });

    test('dust positions are deterministic and stay inside the layer', () {
      const size = Size(1500, 1200);
      for (var k = 0; k < 18; k++) {
        final first = introDustOrigin(k, size);
        final second = introDustOrigin(k, size);
        expect(first, second);
        expect(first.dx, inInclusiveRange(0, size.width));
        expect(first.dy, inInclusiveRange(0, size.height));
      }
    });

    test('top and under background offsets follow transition progress', () {
      const size = Size(1000, 800);
      const direction = Offset(1, 0);
      final start = introPose(incoming: 1, progress: 0, size: size, forward: true);
      final middle = introPose(incoming: 1, progress: .5, size: size, forward: true);
      final end = introPose(incoming: 1, progress: 1, size: size, forward: true);

      expect(start.bgOffsetTop, const Offset(-200, 0));
      expect(middle.bgOffsetTop, const Offset(-100, 0));
      expect(end.bgOffsetTop, Offset.zero);
      expect(start.bgOffsetUnder, Offset.zero);
      expect(middle.bgOffsetUnder, const Offset(50, 0));
      expect(end.bgOffsetUnder, const Offset(100, 0));
      expect(direction.dx, 1);
    });

    test('large slide number alternates right and left', () {
      expect(introNumberOnRight(0), isTrue);
      expect(introNumberOnRight(2), isTrue);
      expect(introNumberOnRight(4), isTrue);
      expect(introNumberOnRight(6), isTrue);
      expect(introNumberOnRight(1), isFalse);
      expect(introNumberOnRight(3), isFalse);
      expect(introNumberOnRight(5), isFalse);
      expect(introNumberOnRight(7), isFalse);
    });
  });
}
