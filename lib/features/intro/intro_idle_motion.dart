import 'dart:math' as math;
import 'package:flutter/material.dart';

class IntroIdleMotion extends StatefulWidget {
  const IntroIdleMotion({super.key, required this.child, required this.enabled, this.machine = false, this.width = 0});
  final Widget child;
  final bool enabled;
  final bool machine;
  final double width;

  @override
  State<IntroIdleMotion> createState() => _IntroIdleMotionState();
}

class _IntroIdleMotionState extends State<IntroIdleMotion> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(seconds: widget.machine ? 6 : 8),
  );

  @override
  void initState() {
    super.initState();
    if (widget.enabled) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant IntroIdleMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _controller.stop();
      _controller.reset();
    }
    if (widget.enabled && !oldWidget.enabled) {
      _controller.reset();
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      if (!widget.enabled) return child!;
      final value = _controller.value * 2 - 1;
      final offset = widget.machine ? Offset(value * widget.width * .03, 0) : Offset(0, -9 * _controller.value);
      final angle = widget.machine ? value * 3 : value * .7;
      return Transform.translate(
        offset: offset,
        child: Transform.rotate(angle: angle * math.pi / 180, child: child),
      );
    },
  );
}
