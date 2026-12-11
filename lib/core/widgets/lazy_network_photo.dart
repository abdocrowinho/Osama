import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// The hosted twin of [LazyPhoto]: the same frame and fade, but the bytes come
/// from a URL and are only asked for once the tile is actually on screen.
class LazyNetworkPhoto extends StatefulWidget {
  const LazyNetworkPhoto({
    super.key,
    required this.url,
    this.cacheWidth = 640,
    this.fit = BoxFit.cover,
    this.background,
    this.preloadUrls = const [],
  });

  final String url;

  /// Decode width in physical pixels; the tiles render at a few hundred
  /// logical pixels, so the 1280px posters are decoded down.
  final int cacheWidth;

  final BoxFit fit;

  /// Colour behind the photo when [fit] leaves empty space.
  final Color? background;

  /// A small look-ahead set requested when this photo enters the viewport.
  /// This warms the image cache without eagerly downloading the whole grid.
  final List<String> preloadUrls;

  @override
  State<LazyNetworkPhoto> createState() => _LazyNetworkPhotoState();
}

class _LazyNetworkPhotoState extends State<LazyNetworkPhoto> {
  final Key _key = UniqueKey();
  bool _load = false;

  void _onVisibility(VisibilityInfo info) {
    if (_load || info.visibleFraction <= 0) return;
    setState(() => _load = true);
    for (final url in widget.preloadUrls.where((url) => url.isNotEmpty && url != widget.url)) {
      precacheImage(
        ResizeImage(NetworkImage(url), width: widget.cacheWidth),
        context,
      ).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: widget.background ?? context.palette.background,
        child: VisibilityDetector(
          key: _key,
          onVisibilityChanged: _onVisibility,
          child: _load
              ? Image.network(
                  widget.url,
                  fit: widget.fit,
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
