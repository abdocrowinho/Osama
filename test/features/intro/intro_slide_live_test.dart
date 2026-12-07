import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/intro/intro_slide_live.dart';
import 'package:osama_marble/features/intro/intro_staggered_copy.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

void main() {
  group('slide live state', () {
    test('forward slide becomes live after its reveal threshold', () {
      const state = IntroState(index: 0, from: 0, target: 1, phase: IntroPhase.animating);
      expect(isSlideLive(index: 1, state: state, progress: .55), isFalse);
      expect(isSlideLive(index: 1, state: state, progress: .56), isTrue);
      expect(isSlideLive(index: 0, state: state, progress: .44), isTrue);
      expect(isSlideLive(index: 0, state: state, progress: .46), isFalse);
    });

    test('reverse slide becomes live as progress moves below .45', () {
      const state = IntroState(index: 1, from: 1, target: 0, phase: IntroPhase.animating);
      expect(isSlideLive(index: 0, state: state, progress: .45), isFalse);
      expect(isSlideLive(index: 0, state: state, progress: .44), isTrue);
      expect(isSlideLive(index: 1, state: state, progress: .56), isTrue);
      expect(isSlideLive(index: 1, state: state, progress: .54), isFalse);
    });

    test('idle and released current slides remain live', () {
      const idle = IntroState(index: 4);
      const released = IntroState(index: 7, phase: IntroPhase.released);
      expect(isSlideLive(index: 4, state: idle, progress: 0), isTrue);
      expect(isSlideLive(index: 7, state: released, progress: 0), isTrue);
      expect(isSlideLive(index: 3, state: idle, progress: 1), isFalse);
    });
  });

  group('staggered copy visibility', () {
    const opacityKey = ValueKey('intro-copy-opacity-0');

    Widget app({required bool live, required bool visible}) => MaterialApp(
      home: Scaffold(
        body: IntroStaggeredCopy(
          key: const ValueKey('copy'),
          live: live,
          visible: visible,
          children: const [Text('Slide copy')],
        ),
      ),
    );

    double opacity(WidgetTester tester) =>
        tester.widget<Opacity>(find.byKey(opacityKey)).opacity;

    Future<void> finishReveal(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump();
    }

    testWidgets('copy remains visible while outgoing and replays when active again', (tester) async {
      await tester.pumpWidget(app(live: true, visible: true));
      await finishReveal(tester);
      await tester.pump();
      expect(opacity(tester), 1);

      await tester.pumpWidget(app(live: false, visible: true));
      await tester.pump();
      expect(opacity(tester), 1);

      await tester.pumpWidget(app(live: true, visible: true));
      await tester.pump();
      expect(opacity(tester), 0);
      await finishReveal(tester);
      expect(opacity(tester), 1);
    });

    testWidgets('forward and reverse transitions leave idle copy fully visible', (tester) async {
      const forward = IntroState(index: 0, from: 0, target: 1, phase: IntroPhase.animating);
      await tester.pumpWidget(app(
        live: isSlideLive(index: 1, state: forward, progress: .56),
        visible: true,
      ));
      await finishReveal(tester);
      await tester.pumpWidget(app(
        live: isSlideLive(index: 1, state: const IntroState(index: 1), progress: 1),
        visible: true,
      ));
      expect(opacity(tester), 1);

      const reverse = IntroState(index: 1, from: 1, target: 0, phase: IntroPhase.animating);
      await tester.pumpWidget(app(
        live: isSlideLive(index: 0, state: reverse, progress: 1),
        visible: true,
      ));
      await tester.pumpWidget(app(
        live: isSlideLive(index: 0, state: reverse, progress: .44),
        visible: true,
      ));
      await finishReveal(tester);
      await tester.pumpWidget(app(
        live: isSlideLive(index: 0, state: const IntroState(index: 0), progress: 0),
        visible: true,
      ));
      expect(opacity(tester), 1);
    });

    testWidgets('copy does not fade back when covered mid-stagger', (tester) async {
      await tester.pumpWidget(app(live: true, visible: true));
      await tester.pump(const Duration(milliseconds: 240));
      await tester.pumpWidget(app(live: false, visible: true));
      await tester.pump();
      expect(opacity(tester), 1);
    });

    testWidgets('copy resets after leaving a slide and replays when returning', (tester) async {
      await tester.pumpWidget(app(live: true, visible: true));
      await finishReveal(tester);
      await tester.pump();
      expect(opacity(tester), 1);

      await tester.pumpWidget(app(live: false, visible: false));
      await tester.pump();
      await tester.pumpWidget(app(live: true, visible: true));
      await tester.pump();
      expect(opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));
      expect(opacity(tester), greaterThan(0));
      expect(opacity(tester), lessThan(1));
      await finishReveal(tester);
      await tester.pump();
      expect(opacity(tester), 1);
    });

    testWidgets('release and reenter keep the current visible copy mounted', (tester) async {
      await tester.pumpWidget(app(live: true, visible: true));
      await finishReveal(tester);
      await tester.pump();
      await tester.pumpWidget(app(live: true, visible: true));
      await tester.pump();
      expect(opacity(tester), 1);
    });
  });
}
