import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/features/intro/intro_background.dart';
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';

class IntroSlide extends StatelessWidget {
  const IntroSlide({super.key, required this.index, required this.size, this.openingExit, this.reduceMotion = false, this.live = true, this.visible = true, this.closingProgress, this.backgroundTime, this.mouse, this.bgOffset});
  final int index;
  final Size size;
  final ValueListenable<double>? openingExit;
  final bool reduceMotion;
  final bool live;
  final bool visible;
  final ValueListenable<double>? closingProgress;
  final ValueListenable<double>? backgroundTime;
  final ValueListenable<Offset>? mouse;
  final ValueListenable<Offset>? bgOffset;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Stack(children: [
        if (backgroundTime != null && mouse != null && bgOffset != null)
          IntroBackground(key: ValueKey('intro-background-$index'), index: index, size: size, time: backgroundTime!, mouse: mouse!, bgOffset: bgOffset!, reduceMotion: reduceMotion)
        else
          Positioned.fill(child: ColoredBox(color: introSlideColors[index])),
        if (index == 0 && openingExit != null)
          ValueListenableBuilder<double>(
            valueListenable: openingExit!,
            builder: (context, value, _) => IntroBookends.opening(size: size, exit: value, reduceMotion: reduceMotion),
          ),
        if (index > 0 && index < 7)
          ContentScene(
              scene: introScenes[index - 1],
              index: index - 1,
              progress: .5,
              size: size,
              reduceMotion: reduceMotion,
              live: live,
              visible: visible,
            ),
        if (index == 7 && closingProgress != null)
          ValueListenableBuilder<double>(
            valueListenable: closingProgress!,
            builder: (context, value, _) => IntroBookends.closing(size: size, progress: value, reduceMotion: reduceMotion),
          ),
      ]),
  );
}
