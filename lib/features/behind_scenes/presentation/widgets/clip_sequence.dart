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
  int _position = 1;
  int _generation = 0;
  bool _disposed = false;
  bool _advancing = false;

  bool get ready => current.value != null;

  Future<VideoPlayerController> _load(int position, {double? offset}) {
    if (offset == null && _loads.containsKey(position)) {
      return _loads[position]!;
    }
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
      try {
        await controller.initialize();
        await controller.setVolume(1);
        if (offset != null && part.offsetInPart > 0) {
          await controller.seekTo(
            Duration(milliseconds: (part.offsetInPart * 1000).round()),
          );
        }
        if (_disposed) {
          await controller.dispose();
          throw StateError('ClipSequence disposed');
        }
        if (offset == null) _loads[part.position] = Future.value(controller);
        return controller;
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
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
  }

  void _tick() {
    if (_disposed) return;
    final controller = current.value;
    if (controller == null) return;
    final value = controller.value;
    final remaining = value.duration - value.position;
    if (_position < partCount && value.isInitialized) {
      if (remaining <= preloadLead) {
        _load(_position + 1).catchError((_) => throw StateError('Next part failed'));
      }
      if ((value.isCompleted ||
              remaining <= const Duration(milliseconds: 80)) &&
          !_advancing) {
        _advance();
      }
    }
    state.value = VideoPlayerValue(
      duration: Duration(milliseconds: (totalSeconds * 1000).round()),
      position: Duration(
        milliseconds: value.position.inMilliseconds +
            _startOffsetSeconds(value.duration) * 1000.round(),
      ),
      isInitialized: true,
      isPlaying: value.isPlaying || _advancing,
      isBuffering: value.isBuffering,
      isCompleted: _position == partCount && value.isCompleted,
    );
  }

  // Cumulative position is resolved server-side for seek responses; for
  // sequential playback, sum the known durations of already completed parts.
  double _startOffsetSeconds(Duration currentDuration) {
    // The endpoint returns each part's duration, so preserve that metadata
    // from the part fetch rather than fetching a manifest containing URLs.
    return _completedSeconds;
  }

  double _completedSeconds = 0;

  Future<void> _advance() async {
    _advancing = true;
    try {
      final previousDuration = current.value?.value.duration.inMilliseconds ?? 0;
      final nextPosition = _position + 1;
      final next = await _load(nextPosition);
      if (_disposed || nextPosition != _position + 1) {
        await next.dispose();
        return;
      }
      _completedSeconds += previousDuration / 1000;
      await next.play();
      _show(nextPosition, next);
    } finally {
      _advancing = false;
      if (!_disposed) _tick();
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
    final requested = (position.inMilliseconds / 1000)
        .clamp(0, totalSeconds);
    final controller = await _load(1, offset: requested);
    if (_disposed || generation != _generation) {
      await controller.dispose();
      return;
    }
    final responsePosition = _pendingSeekPosition;
    _completedSeconds = _pendingSeekStart;
    if (wasPlaying) await controller.play();
    _show(responsePosition, controller);
  }

  int _pendingSeekPosition = 1;
  double _pendingSeekStart = 0;

  void dispose() {
    _disposed = true;
    _generation++;
    current.value?.removeListener(_tick);
    final futures = _loads.values.toSet();
    for (final future in futures) {
      future.then((controller) => controller.dispose()).catchError((_) {});
    }
    _loads.clear();
    state.dispose();
    current.dispose();
  }
}
