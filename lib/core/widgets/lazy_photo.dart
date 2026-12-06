// A photo that only downloads when it is about to be seen. The card keeps its
// shape from the first frame, so nothing jumps when the image arrives.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:visibility_detector/visibility_detector.dart';

class LazyPhoto extends StatefulWidget {
  const LazyPhoto({super.key, required this.asset});

  final String asset;

  @override
  State<LazyPhoto> createState() => _LazyPhotoState();
}

class _LazyPhotoState extends State<LazyPhoto> {
  final Key _key = UniqueKey();
  bool _load = false;

  void _onVisibility(VisibilityInfo info) {
    if (_load || info.visibleFraction <= 0) return;
    setState(() => _load = true);
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    key: _key,
    onVisibilityChanged: _onVisibility,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: context.palette.surface),
        if (_load)
          Image.asset(
            widget.asset,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, sync) => AnimatedOpacity(
              opacity: sync || frame != null ? 1 : 0,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOut,
              child: child,
            ),
          ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: context.palette.brass.withValues(alpha: 0.42),
                width: 1,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    width: 30,
                    height: 2,
                    color: context.palette.brass,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    width: 2,
                    height: 30,
                    color: context.palette.brass,
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    width: 30,
                    height: 2,
                    color: context.palette.brass,
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    width: 2,
                    height: 30,
                    color: context.palette.brass,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
