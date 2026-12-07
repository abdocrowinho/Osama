import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/features/intro/intro_background.dart';
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';

class IntroSlide extends StatelessWidget {
  const IntroSlide({super.key, required this.index, required this.size, this.openingExit = 0, this.parallax = Offset.zero, this.reduceMotion = false, this.live = true, this.closingProgress = 1, this.backgroundTime, this.mouse, this.bgOffset = Offset.zero});
  final int index;
  final Size size;
  final double openingExit;
  final Offset parallax;
  final bool reduceMotion;
  final bool live;
  final double closingProgress;
  final ValueListenable<double>? backgroundTime;
  final ValueListenable<Offset>? mouse;
  final Offset bgOffset;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(children: [
        if (backgroundTime != null && mouse != null)
          IntroBackground(key: ValueKey('intro-background-$index'), index: index, size: size, time: backgroundTime!, mouse: mouse!, bgOffset: bgOffset, reduceMotion: reduceMotion)
        else
          Positioned.fill(child: ColoredBox(color: introSlideColors[index])),
        if (index == 0) IntroBookends.opening(size: size, exit: openingExit, reduceMotion: reduceMotion),
        if (index > 0 && index < 7)
          ContentScene(
              scene: introScenes[index - 1],
              index: index - 1,
              progress: .5,
              size: size,
              reduceMotion: reduceMotion,
              parallax: parallax,
              live: live,
            ),
        if (index == 7) IntroBookends.closing(size: size, progress: closingProgress, reduceMotion: reduceMotion),
      ]),
  );
}
