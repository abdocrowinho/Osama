import 'package:flutter/widgets.dart' show Offset, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/intro/intro_input_gate.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';
import 'package:osama_marble/features/intro/presentation/cubit/intro_cubit.dart';
import 'package:osama_marble/features/intro/presentation/intent/intro_intent.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

void main() {
  group('intro slide pose', () {
    test('forward pose follows the direction at p=0, .5 and 1', () {
      final start = introPose(incoming: 1, progress: 0, size: const Size(1000, 800), forward: true);
      final middle = introPose(incoming: 1, progress: .5, size: const Size(1000, 800), forward: true);
      final end = introPose(incoming: 1, progress: 1, size: const Size(1000, 800), forward: true);
      expect(start.topOffset, const Offset(1000, 0));
      expect(start.underOffset, Offset.zero);
      expect(start.scale, 1);
      expect(start.shade, 0);
      expect(start.rotateX, 0);
      expect(start.rotateY, closeTo(-7 * 0.017453292519943295, 1e-9));
      expect(start.shadowOffset, const Offset(-40, 0));
      expect(middle.topOffset, const Offset(500, 0));
      expect(middle.underOffset.dx, -120);
      expect(middle.scale, .965);
      expect(middle.shade, .31);
      expect(middle.rotateY, closeTo(-3.5 * 0.017453292519943295, 1e-9));
      expect(end.topOffset, Offset.zero);
      expect(end.underOffset.dx, -240);
      expect(end.scale, closeTo(.93, 1e-9));
      expect(end.shade, .62);
      expect(end.rotateY, 0);
    });

    test('reverse pose uses the same pose values while p runs backward', () {
      final start = introPose(incoming: 6, progress: 1, size: const Size(1000, 800), forward: false);
      final middle = introPose(incoming: 6, progress: .5, size: const Size(1000, 800), forward: false);
      final end = introPose(incoming: 6, progress: 0, size: const Size(1000, 800), forward: false);
      expect(start.topOffset, Offset.zero);
      expect(start.underOffset.dy, 192);
      expect(start.rotateX, 0);
      expect(start.shadowOffset, const Offset(0, 40));
      expect(middle.topOffset.dy, -400);
      expect(middle.rotateX, closeTo(-3 * 0.017453292519943295, 1e-9));
      expect(end.topOffset.dy, -800);
      expect(end.underOffset, Offset.zero);
      expect(end.rotateX, closeTo(-6 * 0.017453292519943295, 1e-9));
    });
  });

  group('IntroCubit', () {
    test('allows only one step while animation is busy', () {
      final cubit = IntroCubit();
      cubit.onIntent(const IntroNext());
      cubit.onIntent(const IntroNext());
      expect(cubit.state.phase, IntroPhase.animating);
      expect(cubit.state.from, 0);
      expect(cubit.state.target, 1);
      cubit.onIntent(const IntroAnimationFinished());
      expect(cubit.state.index, 1);
      expect(cubit.state.phase, IntroPhase.idle);
      cubit.close();
    });

    test('next then previous returns to the prior slide with a fresh transition', () {
      final cubit = IntroCubit();
      cubit.onIntent(const IntroNext());
      cubit.onIntent(const IntroAnimationFinished());
      expect(cubit.state.index, 1);

      cubit.onIntent(const IntroPrevious());
      expect(cubit.state.phase, IntroPhase.animating);
      expect(cubit.state.from, 1);
      expect(cubit.state.target, 0);
      cubit.onIntent(const IntroAnimationFinished());
      expect(cubit.state.index, 0);
      expect(cubit.state.phase, IntroPhase.idle);
      cubit.close();
    });

    test('keeps index within 0..7 and releases after the last slide', () {
      final cubit = IntroCubit();
      cubit.onIntent(const IntroPrevious());
      expect(cubit.state.index, 0);
      for (var i = 0; i < 7; i++) {
        cubit.onIntent(const IntroNext());
        cubit.onIntent(const IntroAnimationFinished());
      }
      expect(cubit.state.index, 7);
      cubit.onIntent(const IntroNext());
      expect(cubit.state.target, 8);
      cubit.onIntent(const IntroReleaseFinished());
      expect(cubit.state.phase, IntroPhase.released);
      cubit.onIntent(const IntroNext());
      expect(cubit.state.index, 7);
      cubit.close();
    });

    test('re-enters only when released and scroll offset is at most two', () {
      final cubit = IntroCubit();
      for (var i = 0; i < 7; i++) {
        cubit.onIntent(const IntroNext());
        cubit.onIntent(const IntroAnimationFinished());
      }
      cubit.onIntent(const IntroNext());
      cubit.onIntent(const IntroReleaseFinished());
      cubit.onIntent(const IntroReenter(2.1));
      expect(cubit.state.phase, IntroPhase.released);
      cubit.onIntent(const IntroReenter(2));
      expect(cubit.state.phase, IntroPhase.animating);
      expect(cubit.state.reentering, isTrue);
      cubit.onIntent(const IntroAnimationFinished());
      expect(cubit.state.index, 7);
      expect(cubit.state.phase, IntroPhase.idle);
      cubit.close();
    });
  });

  test('consecutive trackpad events inside 170ms consume one step', () async {
    final gate = IntroInputGate();
    var steps = 0;
    void event() {
      if (gate.consume(12, busy: false)) steps++;
    }
    event();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    event();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    event();
    expect(steps, 1);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    event();
    expect(steps, 2);
    gate.dispose();
  });
}
