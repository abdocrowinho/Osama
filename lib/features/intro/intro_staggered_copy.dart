import 'package:flutter/material.dart';

class IntroStaggeredCopy extends StatefulWidget {
  const IntroStaggeredCopy({super.key, required this.live, required this.children});
  final bool live;
  final List<Widget> children;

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
    if (widget.live) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant IntroStaggeredCopy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.live && !oldWidget.live) _controller.forward(from: 0);
    if (!widget.live && oldWidget.live) _controller.reset();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              final t = CurvedAnimation(
                parent: _controller,
                curve: Interval(start, 1, curve: Curves.easeOutCubic),
              ).value;
              return Opacity(
                opacity: t,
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
