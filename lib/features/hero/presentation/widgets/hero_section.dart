// Opening screen: a marble block that splits open as the visitor scrolls.
// The picture stays pinned while the scroll offset picks the video frame.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:video_player/video_player.dart';

/// Extra scroll distance, in viewport heights, spent opening the stone.
const double _travel = 2.4;

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _progress = ValueNotifier(0);
  VideoPlayerController? _video;
  bool _ready = false;
  bool _seeking = false;
  double _target = 0;
  double _sought = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final video = VideoPlayerController.asset(
      Assets.heroVideo,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _video = video;
    try {
      await video.initialize();
      await video.setVolume(0);
      // Some mobile browsers only draw sought frames after one play call.
      try {
        await video.play();
      } catch (error) {
        debugPrint('Hero video could not be primed: $error');
      }
      await video.pause();
      await video.seekTo(Duration.zero);
      if (!mounted) return;
      setState(() => _ready = true);
      _wake();
    } catch (error) {
      // The poster stays on screen.
      debugPrint('Hero video failed to load: $error');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extent = MediaQuery.sizeOf(context).height * _travel;
    _target = (ScrollOffsetScope.of(context) / extent).clamp(0.0, 1.0);
    _wake();
  }

  void _wake() {
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration _) {
    final gap = _target - _progress.value;
    final settled = gap.abs() < 0.001;
    _progress.value = settled || Layout.reduceMotion(context)
        ? _target
        : _progress.value + gap * 0.14;
    final seeked = _seek();
    if (settled && (seeked || !_ready)) _ticker.stop();
  }

  /// Moves the video to the current progress. Returns true when it is there.
  bool _seek() {
    final video = _video;
    if (!_ready || video == null) return false;
    final last = video.value.duration.inMilliseconds - 50;
    if (last <= 0) return true;
    final wanted = (_progress.value / 0.85).clamp(0.0, 1.0) * last;
    if ((wanted - _sought).abs() < 20) return true;
    if (_seeking) return false;
    _seeking = true;
    _sought = wanted;
    unawaited(video
        .seekTo(Duration(milliseconds: wanted.round()))
        .whenComplete(() => _seeking = false));
    return false;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _progress.dispose();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final extent = height * _travel;
    final pinned = ScrollOffsetScope.of(context).clamp(0.0, extent);
    return SizedBox(
      width: double.infinity,
      height: height + extent,
      child: Align(
        alignment: Alignment.topCenter,
        child: Transform.translate(
          offset: Offset(0, pinned),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: _stage(context),
          ),
        ),
      ),
    );
  }

  Widget _stage(BuildContext context) {
    final mobile = Layout.isMobile(context);
    // Keeps the block in frame when a narrow screen crops the sides.
    final focus = Alignment(mobile ? -0.16 : -0.2, 0);
    const night = AppColors.backgroundDark;
    return ColoredBox(
      color: night,
      child: Stack(fit: StackFit.expand, children: [
        RepaintBoundary(child: _picture(focus)),
        if (!mobile)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [
                  night.withValues(alpha: 0.85),
                  night.withValues(alpha: 0.4),
                  night.withValues(alpha: 0),
                ],
                stops: const [0, 0.35, 0.6],
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                night,
                night.withValues(alpha: mobile ? 0.7 : 0),
                night.withValues(alpha: 0),
              ],
              stops: mobile ? const [0.02, 0.32, 0.62] : const [0, 0.2, 1],
            ),
          ),
        ),
        ValueListenableBuilder<double>(
          valueListenable: _progress,
          builder: (context, progress, _) => _HeroCopy(progress: progress),
        ),
      ]),
    );
  }

  Widget _picture(Alignment focus) {
    final video = _video;
    if (!_ready || video == null) {
      return Image.asset(Assets.heroPoster, fit: BoxFit.cover, alignment: focus);
    }
    final size = video.value.size;
    return FittedBox(
      fit: BoxFit.cover,
      alignment: focus,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: VideoPlayer(video),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.progress});

  final double progress;

  double _phase(double start, double length) =>
      ((progress - start) / length).clamp(0.0, 1.0);

  Widget _rise(double amount, double distance, Widget child) => Opacity(
        opacity: amount,
        child: Transform.translate(
          offset: Offset(0, (1 - amount) * distance),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = Layout.isMobile(context);
    final titleSize = (width * 0.064).clamp(34.0, 84.0);
    final second = _phase(0.35, 0.25);
    final rest = _phase(0.6, 0.2);
    const ink = AppColors.textLight;
    const accent = AppColors.accentDark;

    return Stack(children: [
      Positioned.fill(
        child: PageWidth(
          child: Align(
            alignment: mobile
                ? AlignmentDirectional.bottomStart
                : AlignmentDirectional.centerStart,
            child: Padding(
              padding: EdgeInsets.only(bottom: mobile ? 72 : 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('من قلب الحجر',
                      style: AppText.display(titleSize, color: ink)),
                  _rise(
                    second,
                    40,
                    Text('لقلب بيتك',
                        style: AppText.display(titleSize, color: accent)),
                  ),
                  IgnorePointer(
                    ignoring: rest < 0.5,
                    child: _rise(
                      rest,
                      32,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Text(
                              'رخام لمطبخك وسلمك وحمامك. توريد وتركيب وتشطيب واستشارات.',
                              style: AppText.body(mobile ? 15 : 17, color: ink),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: ink,
                                  foregroundColor: AppColors.textDark,
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 18),
                                ),
                                onPressed: () => context
                                    .read<ContactCubit>()
                                    .onIntent(const ChannelPressed(
                                        ContactChannel.whatsapp)),
                                child: const Text('ابعت صورة مكانك'),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                    foregroundColor: ink),
                                onPressed: () => context
                                    .read<ShellCubit>()
                                    .onIntent(const SectionRequested(
                                        SiteSection.works)),
                                child: const Text('شاهد أعمالنا'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 20,
        child: IgnorePointer(
          child: Opacity(
            opacity: 1 - _phase(0, 0.16),
            child: Text(
              'انزل وافتح الحجر ↓',
              textAlign: TextAlign.center,
              style: AppText.label(color: ink),
            ),
          ),
        ),
      ),
    ]);
  }
}
