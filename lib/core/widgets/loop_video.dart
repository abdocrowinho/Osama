import 'package:flutter/material.dart';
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
  bool _starting = false;
  bool _visible = false;
  bool _disposed = false;

  Future<void> _start() async {
    if (_starting || _disposed || !_visible) return;
    _starting = true;
    VideoPlayerController? candidate;

    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (_disposed || !_visible) return;

      candidate = VideoPlayerController.asset(
        widget.asset,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _controller = candidate;

      await candidate.initialize();
      if (_disposed) return;

      await candidate.setVolume(0);
      await candidate.setLooping(true);
      if (_visible) {
        await candidate.play();
      } else {
        await candidate.pause();
      }

      if (mounted && !_disposed) setState(() => _ready = true);
    } catch (error) {
      debugPrint('LoopVideo failed to initialize: $error');
      if (identical(_controller, candidate)) _controller = null;
      await candidate?.dispose();
    } finally {
      _starting = false;
    }
  }

  void _onVisibility(VisibilityInfo info) {
    if (Layout.reduceMotion(context)) return;

    _visible = info.visibleFraction > 0.2;
    final controller = _controller;

    if (!_visible) {
      if (_ready && controller != null) controller.pause();
      return;
    }

    if (_ready && controller != null) {
      controller.play();
    } else if (controller == null) {
      _start();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: VisibilityDetector(
          key: _detectorKey,
          onVisibilityChanged: _onVisibility,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                widget.poster,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    ColoredBox(color: Theme.of(context).colorScheme.surface),
              ),
              if (_ready) _buildVideo(),
            ],
          ),
        ),
      );

  Widget _buildVideo() {
    final controller = _controller!;
    final size = controller.value.size;
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 260),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}
