import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:visibility_detector/visibility_detector.dart';

class LazyPhoto extends StatefulWidget {
  const LazyPhoto({super.key, this.asset = '', this.url, this.cacheWidth = 640, this.fit = BoxFit.cover, this.background});

  final String asset;

  /// Address of the photo when it comes from the works endpoint. Falls back to
  /// [asset] if the request fails.
  final String? url;

  /// Decode width in physical pixels: the polaroids render at a few hundred
  /// logical pixels, so decoding the full asset wastes memory on phones.
  final int cacheWidth;

  /// [BoxFit.contain] keeps a photo whole when the card frame is a different
  /// shape; the default fills the frame.
  final BoxFit fit;

  /// Colour behind the photo when [fit] leaves empty space; defaults to the
  /// page background.
  final Color? background;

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

  bool get _remote => widget.url != null && widget.url!.isNotEmpty;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: widget.background ?? context.palette.background,
        child: VisibilityDetector(
          key: _key,
          onVisibilityChanged: _onVisibility,
          child: _load ? _photo() : const SizedBox.expand(),
        ),
      );

  Widget _photo() {
    if (_remote) {
      return Image.network(
        widget.url!,
        fit: widget.fit,
        cacheWidth: widget.cacheWidth,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) =>
            widget.asset.isEmpty ? _placeholder() : _local(),
        frameBuilder: _fade,
      );
    }
    return _local();
  }

  Widget _local() => widget.asset.isEmpty
      ? const SizedBox.expand()
      : Image.asset(
          widget.asset,
          fit: widget.fit,
          cacheWidth: widget.cacheWidth,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const SizedBox.expand(),
          frameBuilder: _fade,
        );

  /// A soft paper tone under the photo until its first frame arrives, so a
  /// slow photo reads as loading instead of as an empty card.
  Widget _placeholder() => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE9E4DA), Color(0xFFF3EFE7)],
          ),
        ),
        child: SizedBox.expand(),
      );

  Widget _fade(BuildContext context, Widget child, int? frame, bool sync) {
    final ready = sync || frame != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!ready) _placeholder(),
        AnimatedOpacity(
          opacity: ready ? 1 : 0,
          duration: const Duration(milliseconds: 220),
          child: child,
        ),
      ],
    );
  }
}
