// Small reusable motion pieces: a slow zoom, a masked line reveal and a
// single light sweep. All of them stand still when motion is reduced.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';

class SlowZoom extends StatefulWidget {
  const SlowZoom({
    super.key,
    required this.child,
    this.scaleTo = 1.07,
    this.duration = const Duration(seconds: 24),
  });

  final Widget child;
  final double scaleTo;
  final Duration duration;

  @override
  State<SlowZoom> createState() => _SlowZoomState();
}

class _SlowZoomState extends State<SlowZoom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _scale = Tween<double>(begin: 1, end: widget.scaleTo)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !Layout.reduceMotion(context)) _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Layout.reduceMotion(context)) return widget.child;
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

class MaskedReveal extends StatefulWidget {
  const MaskedReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<MaskedReveal> createState() => _MaskedRevealState();
}

class _MaskedRevealState extends State<MaskedReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _progress =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (Layout.reduceMotion(context)) {
        _controller.value = 1;
        return;
      }
      await Future<void>.delayed(widget.delay);
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Layout.reduceMotion(context)) return widget.child;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - _progress.value) * 44),
          child: Opacity(opacity: _progress.value.clamp(0, 1), child: child),
        ),
        child: widget.child,
      ),
    );
  }
}

class LightSweep extends StatefulWidget {
  const LightSweep({super.key, this.delay = const Duration(milliseconds: 600)});

  final Duration delay;

  @override
  State<LightSweep> createState() => _LightSweepState();
}

class _LightSweepState extends State<LightSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || Layout.reduceMotion(context)) return;
      await Future<void>.delayed(widget.delay);
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (Layout.reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) => AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final v = _controller.value;
            if (v == 0 || v >= 1) return const SizedBox.shrink();
            final dx = (-0.7 + v * 2.4) * constraints.maxWidth;
            return Transform.translate(
              offset: Offset(dx, 0),
              child: Transform.rotate(
                angle: -0.24,
                child: Container(
                  width: 190,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0x00FFFFFF), Color(0x1FFFFFFF), Color(0x00FFFFFF)],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
