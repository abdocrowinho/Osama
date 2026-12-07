import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_staggered_copy.dart';
import 'package:osama_marble/features/intro/intro_idle_motion.dart';

class FinishingScene extends StatelessWidget {
  const FinishingScene({super.key, required this.scene, required this.size, required this.cacheWidth, required this.progress, required this.reduceMotion, this.live = true, this.visible = true});
  final IntroSceneData scene;
  final Size size;
  final int cacheWidth;
  final double progress;
  final bool reduceMotion;
  final bool live;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final mobile = size.width < 860;
    final machineWidth = size.width * (mobile ? .78 : .58);
    final machineHeight = size.height * (mobile ? .32 : .58);
    final sweep = clamp01((progress - .25) / .5);
    final drift = reduceMotion ? 0.0 : (sweep - .5) * machineWidth * .3;
    final machine = IntroIdleMotion(
      machine: true,
      width: machineWidth,
      enabled: !reduceMotion && live,
      child: Transform.translate(
        offset: Offset(drift, 0),
        child: Transform.rotate(
          angle: reduceMotion ? 0 : (sweep - .5) * 6 * mathPiOver180,
          child: RepaintBoundary(
            child: Image.asset(scene.image, fit: BoxFit.contain,
              width: machineWidth, height: machineHeight, cacheWidth: cacheWidth,
              filterQuality: FilterQuality.medium, gaplessPlayback: true),
          ),
        ),
      ),
    );
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: machineWidth, height: machineHeight, child: machine),
        SizedBox(height: size.height * .025),
        SizedBox(
          width: mobile ? size.width * .84 : (size.width * .38).clamp(0.0, 520.0).toDouble(),
          child: RepaintBoundary(child: _copy(mobile)),
        ),
      ]),
    );
  }

  Widget _copy(bool mobile) => IntroStaggeredCopy(
    live: live,
    visible: visible,
    reduceMotion: reduceMotion,
    motionIndex: 5,
    children: [
      Padding(padding: const EdgeInsets.only(bottom: 18),
        child: Text('FINISHING', textAlign: TextAlign.center,
          style: const TextStyle(color: introGold, fontFamily: 'Plex', fontSize: 11, letterSpacing: 4))),
      Padding(padding: const EdgeInsets.only(bottom: 14),
        child: Text(scene.title, textAlign: TextAlign.center,
          style: AppText.display(mobile ? 38 : 72, color: introText), textDirection: TextDirection.rtl)),
      Padding(padding: const EdgeInsets.only(bottom: 22),
        child: Text(scene.description, textAlign: TextAlign.center,
          style: AppText.body(mobile ? 15 : 20, color: introText.withValues(alpha: .8)))),
      if (scene.quote != null)
        Container(
          padding: const EdgeInsetsDirectional.only(start: 16),
          decoration: const BoxDecoration(border: BorderDirectional(start: BorderSide(color: introGold, width: 2))),
          child: Text(scene.quote!, textAlign: TextAlign.center,
            style: AppText.display(mobile ? 16 : 22, color: introGold)),
        ),
    ],
  );
}

const double mathPiOver180 = 0.017453292519943295;
