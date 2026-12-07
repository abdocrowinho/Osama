import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:osama_marble/features/intro/intro_background.dart';
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';
import 'package:osama_marble/features/intro/intro_math.dart';

class IntroSlide extends StatefulWidget {
  const IntroSlide({super.key, required this.index, required this.size, this.openingExit, this.reduceMotion = false, this.live = true, this.visible = true, this.closingProgress, this.mouse, this.bgOffset});
  final int index;
  final Size size;
  final ValueListenable<double>? openingExit;
  final bool reduceMotion;
  final bool live;
  final bool visible;
  final ValueListenable<double>? closingProgress;
  final ValueListenable<Offset>? mouse;
  final ValueListenable<Offset>? bgOffset;

  @override
  State<IntroSlide> createState() => _IntroSlideState();
}

class _IntroSlideState extends State<IntroSlide> with SingleTickerProviderStateMixin {
  bool get _isActive => widget.live && widget.visible;

  late final ValueNotifier<double> _backgroundTime = ValueNotifier(0);
  late final Ticker _backgroundTicker;

  @override
  void initState() {
    super.initState();
    _backgroundTicker = createTicker((elapsed) {
      _backgroundTime.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    });
    if (_isActive && !widget.reduceMotion) _backgroundTicker.start();
  }

  @override
  void didUpdateWidget(covariant IntroSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasActive = oldWidget.live && oldWidget.visible;
    final motionActive = _isActive;
    final motionChanged = widget.reduceMotion != oldWidget.reduceMotion;
    if ((wasActive && !motionActive) || motionChanged) {
      _backgroundTicker.stop();
      _backgroundTime.value = 0;
    }
    if (motionActive && !widget.reduceMotion &&
        (!wasActive || (oldWidget.reduceMotion && !widget.reduceMotion))) {
      _backgroundTime.value = 0;
      _backgroundTicker.start();
    }
  }

  @override
  void dispose() {
    _backgroundTicker.dispose();
    _backgroundTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cacheWidth = introImageCacheWidth(widget.size, MediaQuery.devicePixelRatioOf(context));
    return RepaintBoundary(child: Stack(children: [
      if (widget.mouse != null && widget.bgOffset != null)
        IntroBackground(
          key: ValueKey('intro-background-${widget.index}'),
          index: widget.index,
          size: widget.size,
          time: _backgroundTime,
          mouse: widget.mouse!,
          bgOffset: widget.bgOffset!,
          reduceMotion: widget.reduceMotion,
        )
      else
        Positioned.fill(child: ColoredBox(color: introSlideColors[widget.index])),
      if (widget.index == 0 && widget.openingExit != null)
        IntroBookends.opening(size: widget.size, cacheWidth: cacheWidth, exit: widget.openingExit!, reduceMotion: widget.reduceMotion, live: widget.live),
      if (widget.index > 0 && widget.index < 7)
        ContentScene(
          scene: introScenes[widget.index - 1],
          index: widget.index - 1,
          progress: .5,
          size: widget.size,
          cacheWidth: cacheWidth,
          reduceMotion: widget.reduceMotion,
          live: _isActive,
          visible: widget.visible,
        ),
      if (widget.index == 7 && widget.closingProgress != null)
        IntroBookends.closing(size: widget.size, cacheWidth: cacheWidth, progress: widget.closingProgress!, reduceMotion: widget.reduceMotion),
    ]));
  }
}
