import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

/// A single reels page. The parent supplies a player only for the active clip.
class ClipReelPage extends StatelessWidget {
  const ClipReelPage({
    super.key,
    required this.item,
    required this.active,
    required this.controller,
    required this.failed,
    required this.playing,
    required this.onTap,
  });

  final ClipItem item;
  final bool active;
  final VideoPlayerController? controller;
  final bool failed;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final videoController = controller;
    final ready = videoController?.value.isInitialized ?? false;
    final ratio = videoController != null && videoController.value.aspectRatio > 0
        ? videoController.value.aspectRatio
        : 9 / 16;
    // A phone keeps the full-screen film the wall always opened: the player
    // fills the page and the video element's object-fit: cover (web/index.html)
    // crops the picture to it. A wider screen keeps the reel frame.
    final fullBleed = Layout.isMobile(context);

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            item.posterUrl,
            fit: fullBleed ? BoxFit.cover : BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          if (active && ready)
            if (fullBleed)
              Positioned.fill(child: VideoPlayer(videoController!))
            else
              Center(
                child: AspectRatio(
                  aspectRatio: ratio,
                  child: VideoPlayer(videoController!),
                ),
              ),
          if (active && !ready && !failed) _loading(),
          if (active && failed) _failure(),
          if (active && ready)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
              ),
            ),
          if (active && ready && !playing)
            const IgnorePointer(
              child: Center(
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 76,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _loading() => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );

  Widget _failure() => const Center(
        child: Text(
          'المقطع مش متاح دلوقتي',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
