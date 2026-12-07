import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class IntroStaggeredCopy extends StatefulWidget {
  const IntroStaggeredCopy({super.key, required this.live, required this.children, this.visible = true, this.reduceMotion = false, this.motionIndex = 0});
  final bool live;
  final bool visible;
  final List<Widget> children;
  final bool reduceMotion;
  final int motionIndex;

  @override
  State<IntroStaggeredCopy> createState() => _IntroStaggeredCopyState();
}

class _IntroStaggeredCopyState extends State<IntroStaggeredCopy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _scheduleReveal();
  }

  void _scheduleReveal() {
    _delay?.cancel();
    if (!widget.visible || !widget.live || widget.reduceMotion) return;
    _delay = Timer(const Duration(milliseconds: 190), () {
      if (mounted && widget.visible && widget.live && !widget.reduceMotion) {
        _controller.forward(from: 0);
      }
    });
  }

  @override
  void didUpdateWidget(covariant IntroStaggeredCopy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.visible && oldWidget.visible) {
      _delay?.cancel();
      _controller.reset();
    }
    if (widget.reduceMotion && !oldWidget.reduceMotion) {
      _delay?.cancel();
      _controller.stop();
      _controller.value = 1;
    } else if (!widget.reduceMotion && oldWidget.reduceMotion) {
      _controller.reset();
      _scheduleReveal();
    }
    if (widget.visible && widget.live &&
        (!oldWidget.visible || !oldWidget.live) && !widget.reduceMotion) {
      _controller.reset();
      _scheduleReveal();
    }
    if (widget.visible && oldWidget.live && !widget.live) {
      _delay?.cancel();
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion) return Column(mainAxisSize: MainAxisSize.min, children: widget.children);
    const delays = [0, 120, 240, 380];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          AnimatedBuilder(
            animation: _controller,
            child: widget.children[i],
            builder: (context, child) {
              final delayIndex = i < delays.length ? i : delays.length - 1;
              final start = delays[delayIndex] / 900;
              final raw = ((_controller.value - start) / (1 - start)).clamp(0.0, 1.0).toDouble();
              final t = 1 - math.pow(1 - raw, 3).toDouble();
              final scale = widget.motionIndex % 6 == 2 || widget.motionIndex % 6 == 5 ? .94 + .06 * t : 1.0;
              return Opacity(
                key: ValueKey('intro-copy-opacity-$i'),
                opacity: !widget.visible ? 0 : (widget.live ? t : (_controller.value > 0 ? 1 : 0)),
                child: Transform.translate(
                  offset: _motionOffset(1 - t),
                  child: Transform.scale(scale: scale, child: child),
                ),
              );
            },
          ),
      ],
    );
  }

  Offset _motionOffset(double remaining) {
    switch (widget.motionIndex % 6) {
      case 1: return Offset(-30 * remaining, 0);
      case 2: return Offset(0, 18 * remaining);
      case 3: return Offset(26 * remaining, -8 * remaining);
      case 4: return Offset(0, -22 * remaining);
      case 5: return Offset(-22 * remaining, 16 * remaining);
      default: return Offset(0, 26 * remaining);
    }
  }
}
