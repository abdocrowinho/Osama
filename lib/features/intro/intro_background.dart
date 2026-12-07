import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/features/intro/intro_bg_painters.dart';

class IntroBackground extends StatefulWidget {
  const IntroBackground({
    super.key,
    required this.index,
    required this.size,
    required this.time,
    required this.mouse,
    required this.bgOffset,
    required this.reduceMotion,
  });

  final int index;
  final Size size;
  final ValueListenable<double> time;
  final ValueListenable<Offset> mouse;
  final ValueListenable<Offset> bgOffset;
  final bool reduceMotion;

  @override
  State<IntroBackground> createState() => _IntroBackgroundState();
}

class _IntroBackgroundState extends State<IntroBackground> {
  late IntroBackgroundPainter _painter;

  @override
  void initState() {
    super.initState();
    _painter = _createPainter();
  }

  @override
  void didUpdateWidget(covariant IntroBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        oldWidget.size != widget.size ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _painter = _createPainter();
    }
  }

  IntroBackgroundPainter _createPainter() => IntroBackgroundPainter(
    index: widget.index,
    viewportSize: widget.size,
    time: widget.time,
    mouse: widget.mouse,
    bgOffset: widget.bgOffset,
    reduceMotion: widget.reduceMotion,
  );

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: RepaintBoundary(
      child: ClipRect(
        child: CustomPaint(painter: _painter),
      ),
    ),
  );
}
