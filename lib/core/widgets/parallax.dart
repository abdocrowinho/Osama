// Drifts its child against the page scroll to give the sections depth.
import 'package:flutter/widgets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';

class Parallax extends StatelessWidget {
  const Parallax({
    super.key,
    required this.child,
    this.factor = 0.08,
    this.maxShift = 120,
  });

  final Widget child;
  final double factor;
  final double maxShift;

  @override
  Widget build(BuildContext context) {
    if (Layout.reduceMotion(context)) return child;
    final offset = ScrollOffsetScope.of(context);
    final shift = (offset * factor).clamp(-maxShift, maxShift);
    return Transform.translate(offset: Offset(0, shift), child: child);
  }
}
