import 'package:flutter/foundation.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:video_player/video_player.dart';

typedef GroupPartLoader = Future<ClipPart> Function(
  String groupId, {
  int? position,
  double? offsetSeconds,
});

class ClipSequence {
  ClipSequence({
    required this.groupId,
    required this.partCount,
    required this.totalSeconds,
    required this.loadPart,
  });

  final String groupId;
  final int partCount;
  final double totalSeconds;
  final GroupPartLoader loadPart;
  static const preloadLead = Duration(seconds: 5);

  final ValueNotifier<VideoPlayerValue> state =
      ValueNotifier(const VideoPlayerValue(duration: Duration.zero));
  final ValueNotifier<VideoPlayerController?> current = ValueNotifier(null);
  final Map<int, Future<VideoPlayerController>> _loads = {};
  final Map<int, ClipPart> _parts = {};
  int _position = 1;
  int _generation = 0;
  bool _disposed = false;
  bool _advancing = false;

  bool get ready => current.value != null;

  Future<VideoPlayerController> _load(int position, {double? offset}) {
    final cached = _loads[position];
    if (cached != null && offset == null) return cached;
    final future = () async {
      final part = await loadPart(
        groupId,
        position: offset == null ? position : null,
        offsetSeconds: offset,
      );
      if (_disposed) throw StateError('ClipSequence disposed');
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(part.videoUrl),
      );
      await controller.initialize();
      await controller.setVolume(1);
      if (offset != null && part.offsetInPart > 0) {
        await controller.seekTo(
          Duration(milliseconds: (part.offsetInPart * 1000).round()),
        );
      }
      _parts[part.position] = part;
      if (offset == null) _loads[part.position] = Future.value(controller);
      return controller;
    }();
    if (offset == null) _loads[position] = future;
    return future;
  }

  Future<void> start() async {
    final controller = await _load(1);
    if (_disposed) {
      await controller.dispose();
      return;
    }
    _show(1, controller);
    await controller.play();
  }

  void _show(int position, VideoPlayerController controller) {
    final previous = current.value;
    previous?.removeListener(_tick);
    _position = position;
    controller.addListener(_tick);
    current.value = controller;
    _tick();
    if (previous != null && !identical(previous, controller)) {
      previous.dispose();
    }
    _loads.removeWhere((key, _) => key < position);
    _parts.removeWhere((key, _) => key < position);
  }

  void _tick() {
    if (_disposed) return;
    final controller = current.value;
    if (controller == null) return;
    final value = controller.value;
    final part = _parts[_position];
    final start = part?.startSeconds ?? 0;
    final remaining = value.duration - value.position;
    if (_position < partCount && value.isInitialized) {
      if (remaining <= preloadLead) {
        _load(_position + 1).then((next) {
          if (_disposed || _position + 1 > partCount) next.dispose();
        }).catchError((_) {});
      }
      if ((value.isCompleted || remaining <= const Duration(milliseconds: 80)) &&
          !_advancing) {
        _advance();
      }
    }
    state.value = VideoPlayerValue(
      duration: Duration(milliseconds: (totalSeconds * 1000).round()),
      position: Duration(
        milliseconds: ((start * 1000).round()) + value.position.inMilliseconds,
      ),
      isInitialized: true,
      isPlaying: value.isPlaying || _advancing,
      isBuffering: value.isBuffering,
      isCompleted: _position == partCount && value.isCompleted,
    );
  }

  Future<void> _advance() async {
    _advancing = true;
    try {
      final nextPosition = _position + 1;
      final next = await _load(nextPosition);
      if (_disposed || nextPosition != _position + 1) {
        await next.dispose();
        return;
      }
      await next.play();
      _show(nextPosition, next);
    } finally {
      _advancing = false;
    }
  }

  Future<void> play() async {
    if (_position == partCount && current.value?.value.isCompleted == true) {
      await seekTo(Duration.zero);
    }
    await current.value?.play();
  }

  Future<void> pause() async => current.value?.pause();

  Future<void> seekTo(Duration position) async {
    final generation = ++_generation;
    final wasPlaying = current.value?.value.isPlaying ?? true;
    final target = position.inMilliseconds / 1000;
    final controller = await _load(1, offset: target);
    if (_disposed || generation != _generation) {
      await controller.dispose();
      return;
    }
    if (wasPlaying) await controller.play();
    _show(_parts.values.last.position, controller);
  }

  void dispose() {
    _disposed = true;
    _generation++;
    current.value?.removeListener(_tick);
    final seen = <VideoPlayerController>{};
    for (final future in _loads.values) {
      future.then((controller) {
        if (seen.add(controller)) controller.dispose();
      }).catchError((_) {});
    }
    for (final future in _loads.values) {
      // Controllers are also released by the completion handler above.
    }
    state.dispose();
    current.dispose();
  }
}
