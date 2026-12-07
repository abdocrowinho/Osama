import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/features/intro/intro_section.dart';
import 'package:osama_marble/features/intro/intro_slide.dart';

void main() {
  testWidgets('every step runs a transition, not only the first', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: IntroSection()));
    await tester.pump(const Duration(milliseconds: 200));

    Future<void> step(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(IntroSlide), findsNWidgets(2));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();
      expect(find.byType(IntroSlide), findsOneWidget);
    }

    await step(LogicalKeyboardKey.arrowDown);
    await step(LogicalKeyboardKey.arrowDown);
    await step(LogicalKeyboardKey.arrowUp);
    await step(LogicalKeyboardKey.arrowDown);

    await tester.pumpWidget(const SizedBox());
  });
}
