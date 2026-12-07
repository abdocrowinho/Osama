import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_background.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

/// A slide owns all of its motion: entrance, idle float and background.
/// Becoming active starts it from zero; becoming inactive stops it.
class IntroSlide extends StatefulWidget {
  const IntroSlide({
    super.key,
    required this.index,
    required this.size,
    required this.mouse,
    this.active = true,
    this.reduceMotion = false,
  });

  final int index;
  final Size size;
  final ValueListenable<Offset> mouse;
  final bool active;
  final bool reduceMotion;

  @override
  State<IntroSlide> createState() => _IntroSlideState();
}

class _IntroSlideState extends State<IntroSlide> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );
  final ValueNotifier<double> _time = ValueNotifier(0);
  final ValueNotifier<Offset> _bgOffset = ValueNotifier(Offset.zero);
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    });
    if (!widget.active) _enter.value = 1;
    _sync(restart: true);
  }

  @override
  void didUpdateWidget(covariant IntroSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active ||
        oldWidget.reduceMotion != widget.reduceMotion) {
      _sync(restart: widget.active);
    }
  }

  void _sync({required bool restart}) {
    _ticker.stop();
    if (widget.reduceMotion) {
      _enter.value = 1;
    } else if (!widget.active) {
      _enter.stop();
    } else if (restart) {
      _time.value = 0;
      _ticker.start();
      _enter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _enter.dispose();
    _time.dispose();
    _bgOffset.dispose();
    super.dispose();
  }

  Widget _scene(int cacheWidth) {
    final index = widget.index;
    if (index == 0 || index == 7) {
      return IntroBookendScene(
        opening: index == 0,
        size: widget.size,
        cacheWidth: cacheWidth,
        enter: _enter,
      );
    }
    return ContentScene(
      scene: introScenes[index - 1],
      index: index - 1,
      size: widget.size,
      cacheWidth: cacheWidth,
      enter: _enter,
      idle: widget.active && !widget.reduceMotion,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cacheWidth = introImageCacheWidth(
      widget.size,
      MediaQuery.devicePixelRatioOf(context),
    );
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IntroBackground(
            index: widget.index,
            size: widget.size,
            time: _time,
            mouse: widget.mouse,
            bgOffset: _bgOffset,
            reduceMotion: widget.reduceMotion,
          ),
          _scene(cacheWidth),
        ],
      ),
    );
  }
}
