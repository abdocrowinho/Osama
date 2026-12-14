import 'package:flutter/material.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:video_player/video_player.dart';

class ClipPlaybackControls extends StatelessWidget {
  const ClipPlaybackControls({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, _) => _controls(value),
      );

  Widget _controls(VideoPlayerValue value) {
    final duration = value.duration.inMilliseconds;
    final position = value.position.inMilliseconds
        .clamp(0, duration > 0 ? duration : 0)
        .toDouble();
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xCC1B1A18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _playPause(value),
                _timeLabel(value.position),
                const SizedBox(width: 8),
                Expanded(child: _seekBar(duration, position)),
                const SizedBox(width: 8),
                _timeLabel(value.duration),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _playPause(VideoPlayerValue value) => IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () =>
            value.isPlaying ? controller.pause() : controller.play(),
        color: const Color(0xFFF1EDE5),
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
              : (next) => controller.seekTo(
                    Duration(milliseconds: next.round()),
                  ),
        ),
      );

  Widget _timeLabel(Duration duration) => Text(
        _time(duration),
        textDirection: TextDirection.ltr,
        style: const TextStyle(
          color: Color(0xFFF1EDE5),
          fontSize: 11,
        ),
      );

  String _time(Duration duration) {
    final total = duration.inSeconds;
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '${arabicNumber(minutes)}:${arabicNumber(seconds).padLeft(2, '٠')}';
  }
}
