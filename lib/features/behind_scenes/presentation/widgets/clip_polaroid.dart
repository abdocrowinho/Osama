import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/lazy_network_photo.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

/// A paper print of one clip: poster frame, a play badge, and the film itself
/// once it is asked for. Nothing is fetched until the badge is pressed, so the
/// page carries no video weight until someone wants to watch.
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

  /// Set on a phone: the tile hands the clip to the overlay instead of
  /// playing it inside the frame.
  final ValueChanged<ClipItem>? onOpen;
  final bool hoverEnabled;

  @override
  State<ClipPolaroid> createState() => _ClipPolaroidState();
}

class _ClipPolaroidState extends State<ClipPolaroid> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;
  bool _hovered = false;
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

  /// One clip at a time: starting another one silences this one.
  void _onOtherStarted() {
    final current = widget.playing.value;
    final controller = _controller;
    if (current == widget.item.number || controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
      if (mounted) setState(() {});
    }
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
      candidate = VideoPlayerController.networkUrl(
        Uri.parse(widget.item.videoUrl),
      );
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
      final fallback = widget.item.fallbackVideoUrl;
      if (fallback != null && !_disposed) {
        // This clip is missing on the new host: try the previous one once.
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
        } catch (fallbackError) {
          debugPrint('clip ${widget.item.number} fallback failed: $fallbackError');
          _controller = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  void dispose() {
    _disposed = true;
    widget.playing.removeListener(_onOtherStarted);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Transform.rotate(
        alignment: Alignment.topCenter,
        angle: widget.rotation * math.pi / 180,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: widget.hoverEnabled ? (_) => setState(() => _hovered = true) : null,
          onExit: widget.hoverEnabled ? (_) => setState(() => _hovered = false) : null,
          child: AnimatedRotation(
            alignment: Alignment.topCenter,
            turns: _hovered ? -widget.rotation / 360 : 0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                AnimatedScale(
                  alignment: Alignment.topCenter,
                  scale: _hovered ? 1.12 : 1,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggle,
                    child: _card(),
                  ),
                ),
                _Pin(color: widget.pinColor),
              ],
            ),
          ),
        ),
      );

  Widget _card() {
    final photoHeight = (widget.width - 12) * 9 / 16;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      width: widget.width,
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 22),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EDE5),
        boxShadow: [
          BoxShadow(
            color: _hovered ? const Color(0xA6000000) : const Color(0x88000000),
            blurRadius: _hovered ? 36 : 18,
            offset: Offset(0, _hovered ? 22 : 8),
          ),
        ],
      ),
      child: SizedBox(
        height: photoHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LazyNetworkPhoto(
                      url: widget.item.posterUrl,
                      cacheWidth: 720,
                    ),
                    if (_isReady) _video(),
                    _scrim(),
                    if (!_isPlaying) _playBadge(),
                    if (_loading) _loadingBadge(),
                    if (_failed) _failedNotice(),
                    if (!_isPlaying) _durationBadge(),
                  ],
                ),
              ),
            ),
            _caption(),
          ],
        ),
      ),
    );
  }

  bool get _isReady {
    final controller = _controller;
    return controller != null && controller.value.isInitialized;
  }

  bool get _isPlaying => _isReady && _controller!.value.isPlaying;

  /// The clips are cut tall, so inside this 16:9 frame the film sits whole,
  /// held between the frame's two dark bars: never stretched, never cropped.
  /// The clips are cut tall, so the film gets a tall box of its own inside
  /// this 16:9 frame and sits centred: whole, never stretched, never cropped.
  Widget _video() {
    final controller = _controller!;
    final aspect = controller.value.aspectRatio;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final width = aspect > 0 ? height * aspect : height;
        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: VideoPlayer(controller),
          ),
        );
      },
    );
  }

  /// YouTube's corner stamp: the length, on a dark chip over the frame.
  Widget _durationBadge() {
    if (widget.item.seconds <= 0) return const SizedBox.shrink();
    return Positioned(
      right: 5,
      bottom: 5,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xB31B1A18),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            _duration(widget.item.seconds),
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: Color(0xFFF1EDE5),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _scrim() => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0x33000000),
                const Color(0x00000000),
                const Color(0x4D000000),
              ],
              stops: const [0, .45, 1],
            ),
          ),
        ),
      );

  Widget _playBadge() => Center(
        child: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xCC1B1A18),
            boxShadow: [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Color(0xFFF1EDE5),
            size: 26,
          ),
        ),
      );

  Widget _loadingBadge() => const Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF1EDE5)),
          ),
        ),
      );

  Widget _failedNotice() => Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
          color: const Color(0xCC1B1A18),
          child: const Text(
            'المقطع مش متاح دلوقتي',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Color(0xFFF1EDE5),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _caption() => Positioned(
        top: (widget.width - 12) * 9 / 16 + 2,
        left: 0,
        right: 0,
        height: 16,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.item.title ?? 'مقطع ${arabicNumber(widget.item.number)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1B1A18),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  String _duration(double seconds) {
    final total = seconds.round();
    final minutes = total ~/ 60;
    final rest = total % 60;
    return '${arabicNumber(minutes)}:${arabicNumber(rest)}';
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
        top: -6,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-.35, -.4),
              colors: [
                Color.lerp(color, Colors.white, .42)!,
                color,
                Color.lerp(color, Colors.black, .28)!,
              ],
              stops: const [0, .48, 1],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 3,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      );
}
