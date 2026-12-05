// Muted looping video that loads only when visible and keeps a poster until
// the first frame is ready. Under "reduce motion" the poster stays still.
import 'package:flutter/widgets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class LoopVideo extends StatefulWidget {
  const LoopVideo({super.key, required this.asset, required this.poster});

  final String asset;
  final String poster;

  @override
  State<LoopVideo> createState() => _LoopVideoState();
}

class _LoopVideoState extends State<LoopVideo> {
  final Key _detectorKey = UniqueKey();
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _disposed = false;

  Future<void> _start() async {
    // Let the page paint first; the video must not compete with the first load.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (_disposed) return;
    final controller = VideoPlayerController.asset(
      widget.asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller = controller;
    await controller.initialize();
    if (_disposed) return;
    await controller.setVolume(0);
    await controller.setLooping(true);
    await controller.play();
    if (mounted) setState(() => _ready = true);
  }

  void _onVisibility(VisibilityInfo info) {
    if (Layout.reduceMotion(context)) return;
    final visible = info.visibleFraction > 0.1;
    if (_controller == null) {
      if (visible) _start();
      return;
    }
    if (!_ready) return;
    visible ? _controller!.play() : _controller!.pause();
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: _onVisibility,
      child: Stack(fit: StackFit.expand, children: [
        Image.asset(widget.poster, fit: BoxFit.cover),
        if (_ready) _buildVideo(),
      ]),
    );
  }

  Widget _buildVideo() {
    final size = _controller!.value.size;
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 600),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(_controller!),
        ),
      ),
    );
  }
}
