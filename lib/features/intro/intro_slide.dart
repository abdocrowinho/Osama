import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

class IntroSlide extends StatelessWidget {
  const IntroSlide({super.key, required this.index, required this.size, this.openingExit = 0, this.parallax = Offset.zero, this.reduceMotion = false});
  final int index;
  final Size size;
  final double openingExit;
  final Offset parallax;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ColoredBox(
      color: const [
        Color(0xFF0C0B0A), Color(0xFF0D0D0F), Color(0xFF18130F), Color(0xFF0D1A15),
        Color(0xFF121416), Color(0xFF1B130A), Color(0xFF0F1814), Color(0xFF0C0B0A),
      ][index],
      child: Stack(children: [
        if (index == 0) IntroBookends.opening(size: size, progress: 0, exit: openingExit, reduceMotion: reduceMotion),
        if (index > 0 && index < 7)
          Transform.translate(
            offset: parallax,
            child: ContentScene(
              scene: introScenes[index - 1],
              index: index - 1,
              progress: 1,
              size: size,
              reduceMotion: reduceMotion,
            ),
          ),
        if (index == 7) IntroBookends.closing(size: size, progress: 1, reduceMotion: reduceMotion),
      ]),
    ),
  );
}
