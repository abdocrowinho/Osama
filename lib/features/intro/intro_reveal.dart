import 'package:flutter/material.dart';

/// One entrance step on the slide's own timeline.
class IntroReveal extends StatelessWidget {
  const IntroReveal({
    super.key,
    required this.animation,
    required this.start,
    required this.child,
    this.span = .35,
    this.from = Offset.zero,
    this.angle = 0,
    this.scale = 1,
  });

  final Animation<double> animation;
  final double start, span, angle, scale;
  final Offset from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final curve = Interval(
      start,
      (start + span).clamp(0.0, 1.0).toDouble(),
      curve: Curves.easeOutCubic,
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = curve.transform(animation.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: from * (1 - t),
            child: Transform.rotate(
              angle: angle * (1 - t),
              child: Transform.scale(scale: scale + (1 - scale) * t, child: child),
            ),
          ),
        );
      },
    );
  }
}
