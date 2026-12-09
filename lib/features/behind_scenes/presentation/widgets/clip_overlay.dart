// One clip, opened over the page: a dark screen with the film in it, its own
// sound, and a way back to the wall. Only one can be open, because it is a
// dialog route: opening another closes this one first.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

class ClipOverlay extends StatefulWidget {
  const ClipOverlay({super.key, required this.item});

  final ClipItem item;

  @override
  State<ClipOverlay> createState() => _ClipOverlayState();
}

class _ClipOverlayState extends State<ClipOverlay> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.item.videoUrl),
    );
    _controller = controller;
    try {
      await controller.initialize();
      if (_disposed) return;
      await controller.setVolume(1);
      await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('clip ${widget.item.number} failed: $error');
      if (!mounted) return;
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
  Widget build(BuildContext context) {
    final ready = _controller?.value.isInitialized ?? false;
    final aspect = ready ? _controller!.value.aspectRatio : 16 / 9;
    return Material(
      color: const Color(0xFF0E0D0C),
      child: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: Center(
              child: AspectRatio(
                aspectRatio: aspect > 0 ? aspect : 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (ready) VideoPlayer(_controller!),
                    if (!ready && !_failed) const Center(
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFFF1EDE5)),
                        ),
                      ),
                    ),
                    if (_failed) const Center(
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
              alignment: AlignmentDirectional.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Text(
                  widget.item.title ??
                      'مقطع ${arabicNumber(widget.item.number)}',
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
