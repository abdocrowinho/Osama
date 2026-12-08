import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:visibility_detector/visibility_detector.dart';

class LazyPhoto extends StatefulWidget {
  const LazyPhoto({super.key, required this.asset, this.cacheWidth = 640});

  final String asset;

  /// Decode width in physical pixels: the polaroids render at a few hundred
  /// logical pixels, so decoding the full asset wastes memory on phones.
  final int cacheWidth;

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
  Widget build(BuildContext context) => ColoredBox(
        color: context.palette.background,
        child: VisibilityDetector(
          key: _key,
          onVisibilityChanged: _onVisibility,
          child: _load
              ? Image.asset(
                  widget.asset,
                  fit: BoxFit.cover,
                  cacheWidth: widget.cacheWidth,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => const SizedBox.expand(),
                  frameBuilder: (context, child, frame, sync) =>
                      AnimatedOpacity(
                    opacity: sync || frame != null ? 1 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: child,
                  ),
                )
              : const SizedBox.expand(),
        ),
      );
}
