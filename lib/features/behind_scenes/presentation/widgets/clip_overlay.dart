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
  VoidCallback? _controllerListener;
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
    final clipNumber = _item.number;
    final stopwatch = Stopwatch()..start();

    final previous = _controller;
    final previousListener = _controllerListener;
    _controller = null;
    _controllerListener = null;
    if (previous != null && previousListener != null) {
      previous.removeListener(previousListener);
    }
    await previous?.dispose();
    if (_disposed || generation != _generation) return;

    final controller = VideoPlayerController.networkUrl(
      Uri.parse(_item.videoUrl),
    );
    _controller = controller;
    var firstProgressLogged = false;
    void logFirstPlaybackProgress() {
      if (firstProgressLogged ||
          _disposed ||
          generation != _generation ||
          controller.value.position <= Duration.zero) {
        return;
      }
      firstProgressLogged = true;
      debugPrint(
        '[BTS-PERF] clip=$clipNumber first_playback_progress_ms=${stopwatch.elapsedMilliseconds}',
      );
    }

    _controllerListener = logFirstPlaybackProgress;
    controller.addListener(logFirstPlaybackProgress);
    debugPrint('[BTS-PERF] clip=$clipNumber controller_created_ms=0');

    try {
      await controller.initialize();
      debugPrint(
        '[BTS-PERF] clip=$clipNumber initialize_ms=${stopwatch.elapsedMilliseconds}',
      );
      if (_disposed || generation != _generation) {
        controller.removeListener(logFirstPlaybackProgress);
        await controller.dispose();
        return;
      }

      await controller.setVolume(1);
      debugPrint(
        '[BTS-PERF] clip=$clipNumber set_volume_completed_ms=${stopwatch.elapsedMilliseconds}',
      );

      await controller.play();
      debugPrint(
        '[BTS-PERF] clip=$clipNumber play_future_completed_ms=${stopwatch.elapsedMilliseconds}',
      );
      if (mounted) {
        setState(() {});
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_disposed && generation == _generation) {
            debugPrint(
              '[BTS-PERF] clip=$clipNumber overlay_frame_built_ms=${stopwatch.elapsedMilliseconds}',
            );
          }
        });
      }
    } catch (error) {
      controller.removeListener(logFirstPlaybackProgress);
      if (identical(_controller, controller)) {
        _controller = null;
        _controllerListener = null;
      }
      debugPrint(
        '[BTS-PERF] clip=$clipNumber failed_after_ms=${stopwatch.elapsedMilliseconds}: $error',
      );
      if (!mounted || generation != _generation) return;
      setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    final controller = _controller;
    final listener = _controllerListener;
    if (controller != null && listener != null) {
      controller.removeListener(listener);
    }
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _controller?.value.isInitialized ?? false;
    return Material(
      color: const Color(0xFF0E0D0C),
      child: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            // The player is a platform view on web: Flutter places that DOM
            // element with CSS, and any box narrower than the screen gets its
            // left offset doubled, which pushes a tall clip off the edge. So the
            // player is given the whole screen and the browser letterboxes the
            // picture inside it, the same frame the old box drew.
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
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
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
    );
  }
}
