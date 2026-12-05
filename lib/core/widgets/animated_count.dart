// Counts up to a number, in Arabic-Indic digits, the first time it is seen.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:visibility_detector/visibility_detector.dart';

class AnimatedCount extends StatefulWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 1600),
  });

  final int value;
  final TextStyle style;
  final Duration duration;

  @override
  State<AnimatedCount> createState() => _AnimatedCountState();
}

class _AnimatedCountState extends State<AnimatedCount>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _progress =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  final Key _detectorKey = UniqueKey();
  bool _started = false;

  void _onVisibility(VisibilityInfo info) {
    if (_started || info.visibleFraction < 0.2) return;
    _started = true;
    if (Layout.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
        key: _detectorKey,
        onVisibilityChanged: _onVisibility,
        child: AnimatedBuilder(
          animation: _progress,
          builder: (context, _) => Text(
            arabicNumber((_progress.value * widget.value).round(), pad: 1),
            style: widget.style,
          ),
        ),
      );
}
