import 'dart:math' as math;
import 'package:flutter/material.dart';

class IntroStaggeredCopy extends StatefulWidget {
  const IntroStaggeredCopy({super.key, required this.live, required this.children, this.visible = true, this.reduceMotion = false});
  final bool live;
  final bool visible;
  final List<Widget> children;
  final bool reduceMotion;

  @override
  State<IntroStaggeredCopy> createState() => _IntroStaggeredCopyState();
}

class _IntroStaggeredCopyState extends State<IntroStaggeredCopy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.visible && widget.live && !widget.reduceMotion) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant IntroStaggeredCopy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.visible && oldWidget.visible) _controller.reset();
    if (widget.visible && widget.reduceMotion && !oldWidget.reduceMotion) {
      _controller.stop();
      _controller.value = 1;
    }
    if (widget.visible && oldWidget.visible && oldWidget.live && !widget.live) {
      _controller.stop();
      if (_controller.value > 0) _controller.value = 1;
    }
    if (widget.visible && !oldWidget.visible && widget.live && !widget.reduceMotion) {
      _controller.forward(from: 0);
    } else if (widget.visible && widget.live && (!oldWidget.live || oldWidget.reduceMotion) &&
        !widget.reduceMotion && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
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
              final start = delays[i] / 900;
              final raw = ((_controller.value - start) / (1 - start)).clamp(0.0, 1.0).toDouble();
              final t = 1 - math.pow(1 - raw, 3).toDouble();
              return Opacity(
                key: ValueKey('intro-copy-opacity-$i'),
                opacity: !widget.visible ? 0 : (widget.live ? t : (_controller.value > 0 ? 1 : 0)),
                child: Transform.translate(
                  offset: Offset(0, 26 * (1 - t)),
                  child: child,
                ),
              );
            },
          ),
      ],
    );
  }
}
