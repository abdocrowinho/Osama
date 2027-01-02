import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_sequence.dart';
import 'package:video_player/video_player.dart';

class ClipPlaybackControls extends StatelessWidget {
  ClipPlaybackControls({super.key, required VideoPlayerController controller})
      : value = controller,
        onPlay = controller.play,
        onPause = controller.pause,
        onSeek = controller.seekTo;

  /// Controls for a joined clip: one bar over all of its films.
  ClipPlaybackControls.sequence({super.key, required ClipSequence sequence})
      : value = sequence.state,
        onPlay = sequence.play,
        onPause = sequence.pause,
        onSeek = sequence.seekTo;

  final ValueListenable<VideoPlayerValue> value;
  final Future<void> Function() onPlay;
  final Future<void> Function() onPause;
  final Future<void> Function(Duration) onSeek;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: value,
        builder: (context, value, _) => _controls(context, value),
      );

  Widget _controls(BuildContext context, VideoPlayerValue value) {
    final duration = value.duration.inMilliseconds;
    final position = value.position.inMilliseconds
        .clamp(0, duration > 0 ? duration : 0)
        .toDouble();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.palette.heroBackground.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _playPause(context, value),
          _timeLabel(context, value.position),
          const SizedBox(width: 8),
          Expanded(child: _seekBar(duration, position)),
          const SizedBox(width: 8),
          _timeLabel(context, value.duration),
        ],
      ),
    );
  }

  Widget _playPause(BuildContext context, VideoPlayerValue value) => IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () =>
            value.isPlaying ? onPause() : onPlay(),
        color: context.palette.heroText,
        icon: Icon(
          value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
        ),
      );

  Widget _seekBar(int duration, double position) => Directionality(
        textDirection: TextDirection.ltr,
        child: Slider(
          min: 0,
          max: duration > 0 ? duration.toDouble() : 1,
          value: duration > 0 ? position : 0,
          onChanged: duration <= 0
              ? null
              : (next) => onSeek(
                    Duration(milliseconds: next.round()),
                  ),
        ),
      );

  Widget _timeLabel(BuildContext context, Duration duration) => Text(
        _time(duration),
        textDirection: TextDirection.ltr,
        style: AppText.label(color: context.palette.heroText),
      );

  String _time(Duration duration) {
    final total = duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${arabicNumber(minutes)}:${arabicNumber(seconds).padLeft(2, '٠')}';
  }
}
