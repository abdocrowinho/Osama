// Shares the page scroll offset so parallax pieces can react without
// rebuilding the whole page.
import 'package:flutter/widgets.dart';

class ScrollOffsetScope extends InheritedNotifier<ValueNotifier<double>> {
  const ScrollOffsetScope({
    super.key,
    required ValueNotifier<double> offset,
    required super.child,
    this.jumpTo,
  }) : super(notifier: offset);

  /// Moves the page itself. Used when a viewer closes and the page should
  /// come back to the item the reader stopped on.
  final void Function(double offset)? jumpTo;

  static void jump(BuildContext context, double offset) => context
      .getInheritedWidgetOfExactType<ScrollOffsetScope>()
      ?.jumpTo
      ?.call(offset);

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ScrollOffsetScope>()
          ?.notifier
          ?.value ??
      0;
}
