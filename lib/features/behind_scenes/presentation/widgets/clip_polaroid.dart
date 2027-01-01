import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/lazy_network_photo.dart';
import 'package:osama_marble/core/widgets/pinned_media_card.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

/// Lazy video card. Playback still starts only after an explicit tap.
class ClipPolaroid extends StatefulWidget {
  const ClipPolaroid({
    super.key,
    required this.item,
    required this.width,
    required this.rotation,
    required this.pinColor,
    required this.playing,
    required this.onPlay,
    this.onOpen,
    this.hoverEnabled = true,
  });

  final ClipItem item;
  final double width;
  final double rotation;
  final Color pinColor;
  final ValueListenable<int?> playing;
  final ValueChanged<int?> onPlay;
  final ValueChanged<ClipItem>? onOpen;
  final bool hoverEnabled;

  @override
  State<ClipPolaroid> createState() => _ClipPolaroidState();
}

class _ClipPolaroidState extends State<ClipPolaroid> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    widget.playing.addListener(_onOtherStarted);
  }

  @override
  void didUpdateWidget(covariant ClipPolaroid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.playing, widget.playing)) {
      oldWidget.playing.removeListener(_onOtherStarted);
      widget.playing.addListener(_onOtherStarted);
    }
  }

  void _onOtherStarted() {
    final controller = _controller;
    if (widget.playing.value == widget.item.number ||
        controller == null ||
        !controller.value.isPlaying) {
      return;
    }
    controller.pause();
    if (mounted) setState(() {});
  }

  Future<void> _toggle() async {
    final open = widget.onOpen;
    if (open != null) {
      open(widget.item);
      return;
    }
    final existing = _controller;
    if (existing != null && existing.value.isInitialized) {
      if (existing.value.isPlaying) {
        await existing.pause();
        widget.onPlay(null);
      } else {
        widget.onPlay(widget.item.number);
        await existing.play();
      }
      if (mounted) setState(() {});
      return;
    }
    if (_loading) return;

    setState(() {
      _loading = true;
      _failed = false;
    });
    VideoPlayerController? candidate;
    try {
      candidate = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl));
      _controller = candidate;
      await candidate.initialize();
      if (_disposed) return;
      await candidate.setVolume(1);
      widget.onPlay(widget.item.number);
      await candidate.play();
      if (mounted) setState(() => _loading = false);
    } catch (error) {
      debugPrint('clip ${widget.item.number} failed: $error');
      if (identical(_controller, candidate)) _controller = null;
      await candidate?.dispose();
      await _tryFallback();
    }
  }

  Future<void> _tryFallback() async {
    final fallback = widget.item.fallbackVideoUrl;
    if (fallback != null && !_disposed) {
      try {
        final retry = VideoPlayerController.networkUrl(Uri.parse(fallback));
        _controller = retry;
        await retry.initialize();
        if (_disposed) return;
        await retry.setVolume(1);
        widget.onPlay(widget.item.number);
        await retry.play();
        if (mounted) setState(() => _loading = false);
        return;
      } catch (error) {
        debugPrint('clip ${widget.item.number} fallback failed: $error');
        await _controller?.dispose();
        _controller = null;
      }
    }
    if (mounted) setState(() {
      _loading = false;
      _failed = true;
    });
  }

  @override
  void dispose() {
    _disposed = true;
    widget.playing.removeListener(_onOtherStarted);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PinnedMediaCard(
        width: widget.width,
        rotation: widget.rotation,
        pinColor: widget.pinColor,
        caption: widget.item.title ??
            'مقطع ${arabicNumber(widget.item.number)}',
        hoverEnabled: widget.hoverEnabled,
        onTap: _toggle,
        media: _media(),
      );

  Widget _media() => Stack(
        fit: StackFit.expand,
        children: [
          LazyNetworkPhoto(url: widget.item.posterUrl, cacheWidth: 720),
          if (_isReady) VideoPlayer(_controller!),
          _scrim(),
          if (!_isPlaying) _playBadge(),
          if (_loading) _loadingBadge(),
          if (_failed) _failedNotice(),
          if (!_isPlaying) _durationBadge(),
        ],
      );

  bool get _isReady =>
      _controller != null && _controller!.value.isInitialized;

  bool get _isPlaying => _isReady && _controller!.value.isPlaying;

  Widget _durationBadge() {
    if (widget.item.seconds <= 0) return const SizedBox.shrink();
    return Positioned(
      right: 7,
      bottom: 7,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xB31B1A18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _duration(widget.item.seconds),
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  String _duration(double seconds) {
    final total = seconds.round();
    return '${arabicNumber(total ~/ 60)}:${arabicNumber(total % 60)}';
  }

  Widget _scrim() => const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x33000000),
                Color(0x00000000),
                Color(0x4D000000),
              ],
            ),
          ),
        ),
      );

  Widget _playBadge() => Center(
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xAFFFFFFF),
            border: Border.all(color: Colors.white.withValues(alpha: .8)),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), blurRadius: 18),
            ],
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Color(0xFF29231E),
            size: 42,
          ),
        ),
      );

  Widget _loadingBadge() => const Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );

  Widget _failedNotice() => Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
          color: const Color(0xCC1B1A18),
          child: const Text(
            'المقطع مش متاح دلوقتي',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}
