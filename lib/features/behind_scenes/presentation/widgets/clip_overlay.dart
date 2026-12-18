// One clip, opened over the page: a dark screen with the film in it, its own
// sound, and a way back to the wall. Only one can be open, because it is a
// dialog route: opening another closes this one first.

import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_padding.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_playback_controls.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_sequence.dart';
import 'package:osama_marble/features/behind_scenes/domain/usecases/get_clips.dart';
import 'package:osama_marble/app/di/injector.dart';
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
  ClipSequence? _sequence;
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
    _sequence?.dispose();
    _sequence = null;
    if (_disposed || generation != _generation) return;
    if (_item.isGroup) {
      final sequence = ClipSequence(
        groupId: _item.groupId!,
        partCount: _item.partCount!,
        totalSeconds: _item.seconds,
        loadPart: serviceLocator<GetClips>().fetchGroupPart,
      );
      _sequence = sequence;
      try {
        await sequence.start();
        if (_disposed || generation != _generation) return;
        if (mounted) setState(() {});
      } catch (error) {
        debugPrint('clip ${_item.number} failed: $error');
        if (!mounted || generation != _generation) return;
        setState(() => _failed = true);
      }
      return;
    }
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
    _sequence?.dispose();
    super.dispose();
  }

  /// The film itself, swapped as the parts of a joined clip change.
  Widget _player(ClipSequence? sequence, bool ready) {
    if (ready && sequence != null) {
      return ValueListenableBuilder<VideoPlayerController?>(
        valueListenable: sequence.current,
        builder: (_, controller, __) => controller == null
            ? const SizedBox.shrink()
            : VideoPlayer(controller, key: ObjectKey(controller)),
      );
    }
    if (ready) return VideoPlayer(_controller!);
    return const SizedBox.shrink();
  }

  /// The shape of the file playing now, so a clip with no bars keeps the box
  /// it would have had on its own.
  double? _fileAspect(ClipSequence? sequence) {
    final controller = sequence == null ? _controller : sequence.current.value;
    final value = controller?.value;
    if (value == null || !value.isInitialized) return null;
    return value.aspectRatio;
  }

  /// On a phone the film gets a box of its own shape, so it fills the screen as
  /// far as that shape allows instead of sitting as a strip inside a
  /// screen-shaped box. A clip whose file carries black bars down each side
  /// takes its picture's shape, so the bars fall outside the box: the picture
  /// is shown whole at the largest size the screen allows, nothing of the
  /// footage is cut, and nothing is stretched past its own shape.
  Widget _framed(BuildContext context, Widget player, double? fileAspect) {
    if (MediaQuery.sizeOf(context).width >= 700) return player;
    final aspect = ClipPadding.hasBars(_item.number)
        ? ClipPadding.bandAspect
        : fileAspect;
    if (aspect == null) return player;
    return Center(child: AspectRatio(aspectRatio: aspect, child: player));
  }

  @override
  Widget build(BuildContext context) {
    final sequence = _sequence;
    final ready = sequence != null
        ? sequence.ready
        : (_controller?.value.isInitialized ?? false);
    return Material(
      color: const Color(0xFF0E0D0C),
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            // On a wide screen the player keeps the whole overlay and the
            // video element's object-fit: contain (web/index.html) fits the
            // whole frame inside it. On a phone the film gets a box of its own
            // shape (_framed) and the video element's cover fills that box
            // exactly, so the black bars a file may carry are what falls
            // outside the screen, not the film. Moving or scaling the platform
            // view from Flutter itself pushes it off screen on web, so the
            // filling is done in CSS.
            child: Stack(
              fit: StackFit.expand,
              children: [
                _framed(context, _player(sequence, ready), _fileAspect(sequence)),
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
          if (ready)
            Positioned(
              left: 18,
              right: 18,
              bottom: MediaQuery.paddingOf(context).bottom + 18,
              child: sequence != null
                  ? ClipPlaybackControls.sequence(sequence: sequence)
                  : ClipPlaybackControls(controller: _controller!),
            ),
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
