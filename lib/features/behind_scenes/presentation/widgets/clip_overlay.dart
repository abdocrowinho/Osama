// One clip, opened over the page: a dark screen with the film in it, its own
// sound, and a way back to the wall. Only one can be open, because it is a
// dialog route: opening another closes this one first.

import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

class ClipOverlay extends StatefulWidget {
  const ClipOverlay({
    super.key,
    required this.items,
    required this.index,
    this.onIndexChanged,
  });

  final List<ClipItem> items;
  final int index;

  /// Tells the wall which clip is on screen, so closing can come back to it.
  final ValueChanged<int>? onIndexChanged;

  @override
  State<ClipOverlay> createState() => _ClipOverlayState();
}

class _ClipOverlayState extends State<ClipOverlay> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _disposed = false;
  late int _index = widget.index;
  int _generation = 0;

  ClipItem get _item => widget.items[_index];

  @override
  void initState() {
    super.initState();
    widget.onIndexChanged?.call(_index);
    _open();
  }

  /// The next clip replaces this one: the old player is disposed first so its
  /// sound stops, and the new clip starts on its own with sound.
  void _step(int delta) {
    final count = widget.items.length;
    if (count == 0) return;
    setState(() {
      _index = (_index + delta + count) % count;
      _failed = false;
    });
    widget.onIndexChanged?.call(_index);
    _open();
  }

  Future<void> _open() async {
    final generation = ++_generation;
    final previous = _controller;
    _controller = null;
    await previous?.dispose();
    if (_disposed || generation != _generation) return;
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(_item.videoUrl),
    );
    _controller = controller;
    try {
      await controller.initialize();
      if (_disposed || generation != _generation) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(1);
      await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('clip ${_item.number} failed: $error');
      final fallback = _item.fallbackVideoUrl;
      if (fallback != null && !_disposed && generation == _generation) {
        // This clip is missing on the new host: try the previous one once.
        try {
          final retry = VideoPlayerController.networkUrl(Uri.parse(fallback));
          _controller = retry;
          await retry.initialize();
          if (_disposed || generation != _generation) {
            await retry.dispose();
            return;
          }
          await retry.setVolume(1);
          await retry.play();
          if (mounted) setState(() {});
          return;
        } catch (fallbackError) {
          debugPrint('clip ${_item.number} fallback failed: $fallbackError');
          _controller = null;
        }
      }
      if (!mounted || generation != _generation) return;
      setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget _playbackControls(VideoPlayerController controller) =>
      ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final duration = value.duration.inMilliseconds;
          final position = value.position.inMilliseconds
              .clamp(0, duration > 0 ? duration : 0)
              .toDouble();
          return SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xCC1B1A18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => value.isPlaying
                            ? controller.pause()
                            : controller.play(),
                        color: const Color(0xFFF1EDE5),
                        icon: Icon(value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded),
                      ),
                      Text(
                        _time(value.position),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: Color(0xFFF1EDE5), fontSize: 11),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Slider(
                            min: 0,
                            max: duration > 0 ? duration.toDouble() : 1,
                            value: duration > 0 ? position : 0,
                            onChanged: duration <= 0
                                ? null
                                : (next) => controller.seekTo(
                                      Duration(milliseconds: next.round()),
                                    ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _time(value.duration),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: Color(0xFFF1EDE5), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );

  String _time(Duration duration) {
    final total = duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${arabicNumber(minutes)}:${arabicNumber(seconds).padLeft(2, '٠')}';
  }

  Widget build(BuildContext context) {
    final ready = _controller?.value.isInitialized ?? false;
    return Material(
      color: const Color(0xFF0E0D0C),
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            // The player keeps the whole overlay, and the video element's
            // object-fit: contain (web/index.html) fits the whole frame inside
            // it, letterboxed on the dark screen: no crop, no stretch, whatever
            // the screen's shape. Sizing the platform view from Flutter with a
            // narrower box moves it off screen on web.
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (ready) VideoPlayer(_controller!),
                if (!ready && !_failed)
                  const Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFF1EDE5),
                        ),
                      ),
                    ),
                  ),
                if (_failed)
                  const Center(
                    child: Text(
                      'المقطع مش متاح دلوقتي',
                      style: TextStyle(
                        color: Color(0xFFF1EDE5),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                  color: const Color(0xFFF1EDE5),
                  tooltip: 'قفل',
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton(
                  onPressed: () => _step(-1),
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    size: 34,
                    textDirection: TextDirection.ltr,
                  ),
                  color: const Color(0xFFF1EDE5),
                  tooltip: 'اللي قبله',
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: IconButton(
                  onPressed: () => _step(1),
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    size: 34,
                    textDirection: TextDirection.ltr,
                  ),
                  color: const Color(0xFFF1EDE5),
                  tooltip: 'اللي بعده',
                ),
              ),
            ),
          ),
          if (ready) _playbackControls(_controller!),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 78),
                child: Text(
                  _item.title ?? 'مقطع ${arabicNumber(_item.number)}',
                  style: const TextStyle(
                    color: Color(0xFFF1EDE5),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

}
