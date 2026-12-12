import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

/// Full-screen vertical reels viewer. Only the active page owns a player.
class ClipOverlay extends StatefulWidget {
  const ClipOverlay({
    super.key,
    required this.items,
    required this.index,
    this.onIndexChanged,
  });

  final List<ClipItem> items;
  final int index;
  final ValueChanged<int>? onIndexChanged;

  @override
  State<ClipOverlay> createState() => _ClipOverlayState();
}

class _ClipOverlayState extends State<ClipOverlay> {
  VideoPlayerController? _controller;
  late int _index = widget.items.isEmpty
      ? 0
      : widget.index.clamp(0, widget.items.length - 1);
  late final PageController _pageController = PageController(initialPage: _index);
  bool _failed = false;
  bool _muted = false;
  bool _disposed = false;
  int _generation = 0;

  ClipItem get _item => widget.items[_index];
  bool get _ready => _controller?.value.isInitialized ?? false;
  bool get _playing => _ready && _controller!.value.isPlaying;

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty) {
      widget.onIndexChanged?.call(_index);
      _open();
    }
  }

  void _onPageChanged(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      _failed = false;
    });
    widget.onIndexChanged?.call(index);
    _open();
  }

  Future<void> _open() async {
    if (widget.items.isEmpty || _disposed) return;
    final generation = ++_generation;
    final previous = _controller;
    _controller = null;
    if (mounted) setState(() => _failed = false);
    await previous?.dispose();
    if (_disposed || generation != _generation) return;

    final item = _item;
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(item.videoUrl),
    );
    _controller = controller;
    try {
      await controller.initialize();
      if (_disposed || generation != _generation) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(_muted ? 0 : 1);
      await controller.play();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('clip \${item.number} failed: $error');
      await controller.dispose();
      if (identical(_controller, controller)) _controller = null;
      if (_disposed || generation != _generation) return;
      await _tryFallback(item, generation);
    }
  }

  Future<void> _tryFallback(ClipItem item, int generation) async {
    final fallback = item.fallbackVideoUrl;
    if (fallback == null) {
      _showFailure(generation);
      return;
    }
    final retry = VideoPlayerController.networkUrl(Uri.parse(fallback));
    _controller = retry;
    try {
      await retry.initialize();
      if (_disposed || generation != _generation) {
        await retry.dispose();
        return;
      }
      await retry.setLooping(true);
      await retry.setVolume(_muted ? 0 : 1);
      await retry.play();
      if (mounted) setState(() {});
    } catch (error) {
      debugPrint('clip \${item.number} fallback failed: $error');
      await retry.dispose();
      if (identical(_controller, retry)) _controller = null;
      _showFailure(generation);
    }
  }

  void _showFailure(int generation) {
    if (!mounted || _disposed || generation != _generation) return;
    setState(() => _failed = true);
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null || !_ready) return;
    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleMute() async {
    _muted = !_muted;
    final controller = _controller;
    if (controller != null && _ready) {
      await controller.setVolume(_muted ? 0 : 1);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _pageController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return const Material(
        color: Colors.black,
        child: Center(
          child: Text(
            'مفيش فيديوهات متاحة',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Material(
      color: Colors.black,
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: widget.items.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) => _buildPage(index),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: _circleButton(
                    icon: Icons.close_rounded,
                    tooltip: 'قفل',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _counter(),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: 14,
                    bottom: 76,
                  ),
                  child: _circleButton(
                    icon: _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    tooltip: _muted ? 'تشغيل الصوت' : 'كتم الصوت',
                    onPressed: _toggleMute,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 72, 24),
                  child: Text(
                    _item.title ?? 'مقطع \${arabicNumber(_item.number)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Colors.black87, blurRadius: 8),
                      ],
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

  Widget _buildPage(int index) {
    final item = widget.items[index];
    final active = index == _index;
    final controller = active ? _controller : null;
    final ready = controller?.value.isInitialized ?? false;
    final ratio = ready && controller!.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 9 / 16;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            item.posterUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          if (active && ready)
            Center(
              child: AspectRatio(
                aspectRatio: ratio,
                child: VideoPlayer(controller),
              ),
            ),
          if (active && !ready && !_failed) _loading(),
          if (active && _failed) _failure(),
          if (active && ready)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePlayback,
              ),
            ),
          if (active && ready && !_playing)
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

  Widget _counter() => Text(
        '\${arabicNumber(_index + 1)} / \${arabicNumber(widget.items.length)}',
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Colors.black87, blurRadius: 8)],
        ),
      );

  Widget _circleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) =>
      DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0x66000000),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          icon: Icon(icon, color: Colors.white, size: 22),
        ),
      );
}
