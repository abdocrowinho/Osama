import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_bg_painters.dart';

class IntroBackground extends StatelessWidget {
  const IntroBackground({
    super.key,
    required this.index,
    required this.size,
    required this.ticker,
    required this.mouse,
    required this.bgOffset,
    required this.reduceMotion,
  });

  final int index;
  final Size size;
  final Animation<double> ticker;
  final ValueListenable<Offset> mouse;
  final Offset bgOffset;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(
          painter: IntroBackgroundPainter(
            index: index,
            viewportSize: size,
            ticker: ticker,
            mouse: mouse,
            bgOffset: bgOffset,
            reduceMotion: reduceMotion,
          ),
        ),
      ),
    ),
  );
}
