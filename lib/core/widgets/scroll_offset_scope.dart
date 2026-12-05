// Shares the page scroll offset so parallax pieces can react without
// rebuilding the whole page.
import 'package:flutter/widgets.dart';

class ScrollOffsetScope extends InheritedNotifier<ValueNotifier<double>> {
  const ScrollOffsetScope({
    super.key,
    required ValueNotifier<double> offset,
    required super.child,
  }) : super(notifier: offset);

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ScrollOffsetScope>()
          ?.notifier
          ?.value ??
      0;
}
