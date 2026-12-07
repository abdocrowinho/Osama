import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_staggered_copy.dart';
import 'package:osama_marble/features/intro/intro_idle_motion.dart';

class FinishingScene extends StatelessWidget {
  const FinishingScene({super.key, required this.scene, required this.size, required this.progress, required this.reduceMotion, this.parallax = Offset.zero, this.live = true});
  final IntroSceneData scene;
  final Size size;
  final double progress;
  final bool reduceMotion;
  final Offset parallax;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final mobile = size.width < 860;
    final width = size.width * (mobile ? .86 : .42);
    final height = size.height * (mobile ? .40 : .76);
    final left = mobile ? (size.width - width) / 2 : size.width * .28 - width / 2;
    final top = mobile ? size.height * .035 : (size.height - height) / 2;
    final sweep = clamp01((progress - .25) / .5);
    final drift = reduceMotion ? 0.0 : (sweep - .5) * width * .3;
    final machine = Transform.translate(
      offset: Offset(drift + parallax.dx, parallax.dy),
      child: Transform.rotate(
        angle: (reduceMotion ? 0 : (sweep - .5) * 6 * mathPiOver180) + ((parallax.dx / size.width + parallax.dy / size.height) * 9 * mathPiOver180),
        child: IntroIdleMotion(
          machine: true,
          width: width,
          enabled: !reduceMotion,
          child: Image.asset(scene.image, fit: BoxFit.contain, width: width, height: height),
        ),
      ),
    );
    return Stack(children: [
      Positioned(left: left, top: top, width: width, height: height, child: machine),
      Positioned.fill(
        top: mobile ? size.height * .45 : 0,
        child: Align(
          alignment: mobile ? Alignment.center : Alignment.centerRight,
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: mobile ? size.width * .07 : size.width * .06),
            child: SizedBox(
              width: mobile ? size.width * .86 : (size.width * .44).clamp(0.0, 560.0).toDouble(),
              child: Transform.translate(
            offset: Offset(parallax.dx * .5, parallax.dy * .5),
            child: IntroStaggeredCopy(live: live, reduceMotion: reduceMotion, children: [
                  Padding(padding: const EdgeInsets.only(bottom: 18), child: const Text('FINISHING', style: TextStyle(color: introGold, fontFamily: 'Plex', fontSize: 11, letterSpacing: 4))),
                  Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(scene.title, style: AppText.display(mobile ? 38 : 84, color: introText), textDirection: TextDirection.rtl)),
                  Padding(padding: const EdgeInsets.only(bottom: 22), child: Text(scene.description, textAlign: mobile ? TextAlign.center : TextAlign.start, style: AppText.body(mobile ? 15 : 22, color: introText.withValues(alpha: .8)))),
                  if (scene.quote != null)
                    Container(
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      decoration: const BoxDecoration(border: BorderDirectional(start: BorderSide(color: introGold, width: 2))),
                      child: Text(scene.quote!, style: AppText.display(mobile ? 16 : 22, color: introGold)),
                    ),
              ]),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

const double mathPiOver180 = 0.017453292519943295;
