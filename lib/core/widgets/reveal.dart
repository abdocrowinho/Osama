// Fades and lifts its child once, the first time it scrolls into view.
import 'package:flutter/widgets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';

class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.rise = 0.05,
    this.scaleFrom = 0.985,
    this.duration = const Duration(milliseconds: 1000),
  });

  final Widget child;
  final Duration delay;
  final double rise;
  final double scaleFrom;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  final Key _detectorKey = UniqueKey();
  bool _shown = false;

  Future<void> _onVisibility(VisibilityInfo info) async {
    if (_shown || info.visibleFraction < 0.12) return;
    await Future<void>.delayed(widget.delay);
    if (mounted) setState(() => _shown = true);
  }

  @override
  Widget build(BuildContext context) {
    if (Layout.reduceMotion(context)) return widget.child;
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: _onVisibility,
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: Duration(milliseconds: (widget.duration.inMilliseconds * 0.8).round()),
        curve: Curves.easeOutCubic,
        child: AnimatedSlide(
          offset: _shown ? Offset.zero : Offset(0, widget.rise),
          duration: widget.duration,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: _shown ? 1 : widget.scaleFrom,
            duration: widget.duration,
            curve: Curves.easeOutCubic,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
