import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/intro/content_scene.dart';
import 'package:osama_marble/features/intro/intro_bookends.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

class IntroSection extends StatelessWidget {
  const IntroSection({super.key});

  static const sceneCount = 8;

  static double trackHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height * sceneCount * 1.1;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final viewportHeight = size.height;
    final track = viewportHeight * sceneCount * 1.1;
    final offset = ScrollOffsetScope.of(context);
    final maxOffset = track - viewportHeight;
    final pinnedOffset = offset.clamp(0.0, maxOffset).toDouble();
    final progress = clamp01(offset / maxOffset);
    final sceneProgress = progress * sceneCount;
    final reduceMotion = Layout.reduceMotion(context);

    return SizedBox(
      height: track,
      child: Stack(children: [
        Positioned(
          top: pinnedOffset,
          left: 0,
          right: 0,
          height: viewportHeight,
          child: ClipRect(
            child: _Stage(
              size: size,
              progress: progress,
              sceneProgress: sceneProgress,
              reduceMotion: reduceMotion,
            ),
          ),
        ),
      ]),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    required this.size,
    required this.progress,
    required this.sceneProgress,
    required this.reduceMotion,
  });

  final Size size;
  final double progress;
  final double sceneProgress;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: introBackground,
        child: Stack(children: [
          _outroGradient(context),
          ..._sceneWidgets(),
          _progressIndicator(),
        ]),
      );

  List<Widget> _sceneWidgets() {
    final activeIndex =
        sceneProgress.floor().clamp(0, IntroSection.sceneCount - 1).toInt();
    final localProgress = sceneProgress - activeIndex;
    final layers = <Widget>[];

    if (_isSceneVisible(sceneProgress, 0)) {
      layers.add(Positioned.fill(
        child: IntroBookends.opening(
          size: size,
          progress: localProgress,
          exit: reduceMotion ? 0 : IntroPhase.fromProgress(localProgress).exit,
          reduceMotion: reduceMotion,
        ),
      ));
    }

    for (var i = 0; i < introScenes.length; i++) {
      if (!_isSceneVisible(sceneProgress, i + 1)) continue;
      layers.add(Positioned.fill(
        child: ContentScene(
          scene: introScenes[i],
          index: i,
          progress: clamp01(sceneProgress - (i + 1)),
          size: size,
          reduceMotion: reduceMotion,
        ),
      ));
    }

    if (_isSceneVisible(sceneProgress, 7)) {
      layers.add(Positioned.fill(
        child: IntroBookends.closing(
          size: size,
          progress: localProgress,
          reduceMotion: reduceMotion,
        ),
      ));
    }
    return layers;
  }

  Widget _outroGradient(BuildContext context) => progress <= .88
      ? const SizedBox.shrink()
      : Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 220,
          child: Opacity(
            opacity: clamp01((progress - .88) / .12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    introBackground.withValues(alpha: 0),
                    context.palette.background,
                  ],
                ),
              ),
            ),
          ),
        );

  Widget _progressIndicator() => Positioned(
        top: 0,
        left: 0,
        width: size.width * progress,
        height: 3,
        child: const ColoredBox(color: introGold),
      );

  bool _isSceneVisible(double progress, int index) {
    final local = progress - index;
    return local >= -.01 && local <= 1.01;
  }
}
