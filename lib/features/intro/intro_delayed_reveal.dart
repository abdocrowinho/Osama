import 'dart:async';
import 'package:flutter/material.dart';

class IntroDelayedReveal extends StatefulWidget {
  const IntroDelayedReveal({
    super.key,
    required this.child,
    required this.delay,
    required this.duration,
    required this.reduceMotion,
    this.beginY = 0,
  });
  final Widget child;
  final Duration delay, duration;
  final bool reduceMotion;
  final double beginY;

  @override
  State<IntroDelayedReveal> createState() => _IntroDelayedRevealState();
}

class _IntroDelayedRevealState extends State<IntroDelayedReveal> {
  Timer? _timer;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  void _schedule() {
    if (widget.reduceMotion || widget.delay == Duration.zero) {
      _ready = true;
      return;
    }
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void didUpdateWidget(covariant IntroDelayedReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && !oldWidget.reduceMotion) {
      _timer?.cancel();
      _ready = true;
    } else if (!widget.reduceMotion && oldWidget.reduceMotion) {
      _ready = false;
      _schedule();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduceMotion) return widget.child;
    if (!_ready) {
      return Opacity(
        opacity: 0,
        child: Transform.translate(offset: Offset(0, widget.beginY), child: widget.child),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, widget.beginY * (1 - value)),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
