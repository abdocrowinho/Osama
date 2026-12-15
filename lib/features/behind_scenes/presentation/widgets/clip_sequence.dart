// Several films played as one: the next one starts loading while the current
// one still has a few seconds to go, and takes over the moment it ends, so the
// join does not stall. It reports one position and one length for the whole.

import 'package:flutter/foundation.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

class ClipSequence {
  ClipSequence(this.parts);

  final List<ClipPart> parts;

  /// How long before the end of one film the next one starts loading.
  static const preloadLead = Duration(seconds: 5);

  /// The whole, as one value: position summed over the films so far, duration
  /// the sum of the lengths.
  final ValueNotifier<VideoPlayerValue> state =
      ValueNotifier(const VideoPlayerValue(duration: Duration.zero));

  /// The film on screen, null until the first one is ready.
  final ValueNotifier<VideoPlayerController?> current = ValueNotifier(null);

  final Map<int, Future<VideoPlayerController>> _loads = {};
  final Map<int, VideoPlayerController> _controllers = {};
  int _index = 0;
  bool _disposed = false;
  bool _advancing = false;

  bool get ready => current.value != null;

  Future<VideoPlayerController> _load(int index) => _loads.putIfAbsent(index, () async {
        final controller =
            VideoPlayerController.networkUrl(Uri.parse(parts[index].videoUrl));
        _controllers[index] = controller;
        await controller.initialize();
        await controller.setVolume(1);
        return controller;
      });

  Future<void> start() async {
    final first = await _load(0);
    if (_disposed) return;
    _show(0, first);
    await first.play();
  }

  void _show(int index, VideoPlayerController controller) {
    final previous = current.value;
    previous?.removeListener(_tick);
    _index = index;
    controller.addListener(_tick);
    current.value = controller;
    _tick();
    if (previous != null) {
      _controllers.removeWhere((_, value) => identical(value, previous));
      _loads.removeWhere((key, _) => !_controllers.containsKey(key) && key < index);
      previous.dispose();
    }
  }

  double _length(int index) {
    final controller = _controllers[index];
    final real = controller?.value.isInitialized ?? false
        ? controller!.value.duration.inMilliseconds / 1000
        : 0.0;
    return real > 0 ? real : parts[index].seconds;
  }

  double get _total {
    var sum = 0.0;
    for (var i = 0; i < parts.length; i++) {
      sum += _length(i);
    }
    return sum;
  }

  void _tick() {
    if (_disposed) return;
    final controller = current.value;
    if (controller == null) return;
    final v = controller.value;
    var before = 0.0;
    for (var i = 0; i < _index; i++) {
      before += _length(i);
    }
    final isLast = _index == parts.length - 1;
    final remaining = v.duration - v.position;
    if (!isLast && v.isInitialized && v.duration > Duration.zero) {
      if (remaining <= preloadLead) _load(_index + 1);
      final ended = v.isCompleted || remaining <= const Duration(milliseconds: 80);
      if (ended && !_advancing) _advance();
    }
    state.value = VideoPlayerValue(
      duration: Duration(milliseconds: (_total * 1000).round()),
      position: Duration(milliseconds: ((before * 1000).round()) + v.position.inMilliseconds),
      isInitialized: true,
      isPlaying: v.isPlaying || _advancing,
      isBuffering: v.isBuffering,
      isCompleted: isLast && v.isCompleted,
    );
  }

  Future<void> _advance() async {
    _advancing = true;
    try {
      final next = _index + 1;
      final controller = await _load(next);
      if (_disposed) return;
      await controller.play();
      _show(next, controller);
    } finally {
      _advancing = false;
    }
  }

  Future<void> play() async {
    final controller = current.value;
    if (controller == null) return;
    final v = controller.value;
    if (_index == parts.length - 1 && v.isCompleted) {
      await seekTo(Duration.zero);
    }
    await current.value?.play();
  }

  Future<void> pause() async => current.value?.pause();

  /// A point on the whole: the film that holds it is brought up and put there.
  Future<void> seekTo(Duration position) async {
    var left = position.inMilliseconds / 1000;
    var target = 0;
    while (target < parts.length - 1 && left >= _length(target)) {
      left -= _length(target);
      target++;
    }
    final controller = await _load(target);
    if (_disposed) return;
    final wasPlaying = current.value?.value.isPlaying ?? true;
    if (target != _index) {
      await controller.seekTo(Duration(milliseconds: (left * 1000).round()));
      if (wasPlaying) await controller.play();
      _show(target, controller);
    } else {
      await controller.seekTo(Duration(milliseconds: (left * 1000).round()));
    }
  }

  void dispose() {
    _disposed = true;
    current.value?.removeListener(_tick);
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _loads.clear();
    state.dispose();
    current.dispose();
  }
}
