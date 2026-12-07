import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';

/// Moves one slide layer. The widget tree is identical while idle and while
/// moving, so a slide keeps its state when its transition ends.
class IntroSlideLayer extends StatelessWidget {
  const IntroSlideLayer({
    super.key,
    required this.animation,
    required this.size,
    required this.topIndex,
    required this.isTop,
    required this.moving,
    required this.forward,
    required this.reduceMotion,
    required this.child,
  });

  final Animation<double> animation;
  final Size size;
  final int topIndex;
  final bool isTop, moving, forward, reduceMotion;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          // 0 → the top slide is off screen, 1 → it covers the stage.
          final t = moving ? ease(animation.value) : 1.0;
          final p = !moving || forward ? t : 1 - t;
          final pose = introPose(
            incoming: topIndex,
            progress: p,
            size: size,
            forward: forward,
          );
          final slide = moving && !reduceMotion;
          final offset = !slide
              ? Offset.zero
              : (isTop ? pose.topOffset : pose.underOffset);
          return Opacity(
            opacity: moving && reduceMotion ? (isTop ? p : 1 - p) : 1,
            child: Transform.translate(
              offset: offset,
              child: Transform.scale(
                scale: slide && !isTop ? pose.scale : 1,
                child: _shaded(child!, slide && !isTop ? pose.shade : 0),
              ),
            ),
          );
        },
      );

  Widget _shaded(Widget child, double shade) => Stack(
        fit: StackFit.expand,
        children: [
          child,
          IgnorePointer(
            child: ColoredBox(color: Colors.black.withValues(alpha: shade)),
          ),
        ],
      );
}
