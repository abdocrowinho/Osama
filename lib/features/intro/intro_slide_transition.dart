import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';
import 'package:osama_marble/features/intro/intro_slide.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

Widget composeIntroSlides({
  required IntroState state,
  required Size size,
  required bool reduced,
  required bool moving,
  required double progress,
  required IntroPose pose,
  required Widget top,
  required Widget under,
}) {
  if (!moving) return IntroSlide(index: state.index, size: size, reduceMotion: reduced);
  if (reduced) {
    return Stack(fit: StackFit.expand, children: [
      Opacity(opacity: progress, child: top),
      Opacity(opacity: 1 - progress, child: under),
    ]);
  }
  return Stack(fit: StackFit.expand, children: [
    Transform.translate(
      offset: pose.underOffset,
      child: Transform.scale(
        scale: pose.scale,
        child: Stack(fit: StackFit.expand, children: [
          under,
          ColoredBox(color: Colors.black.withValues(alpha: pose.shade)),
        ]),
      ),
    ),
    Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, .0006)
        ..rotateX(pose.rotateX)
        ..rotateY(pose.rotateY)
        ..translate(pose.topOffset.dx, pose.topOffset.dy),
      child: DecoratedBox(
        decoration: BoxDecoration(boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .7), blurRadius: 90, offset: pose.shadowOffset),
        ]),
        child: top,
      ),
    ),
  ]);
}
