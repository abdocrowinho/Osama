import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_reveal.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

const _textFrom = <Offset>[
  Offset(0, 60), Offset(90, 0), Offset(-90, 0),
  Offset(0, 45), Offset(0, -60), Offset.zero,
];
const _textScale = <double>[1, 1, 1, .85, 1, .75];

/// Slide text, revealed line by line shortly after the image.
class IntroCopy extends StatelessWidget {
  const IntroCopy({
    super.key,
    required this.scene,
    required this.index,
    required this.mobile,
    required this.enter,
  });

  final IntroSceneData scene;
  final int index;
  final bool mobile;
  final Animation<double> enter;

  TextAlign get _align => mobile ? TextAlign.center : TextAlign.start;

  @override
  Widget build(BuildContext context) {
    final lines = <Widget>[
      _tag(),
      _title(),
      _description(),
      if (scene.quote != null) _quote(),
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lines.length; i++)
            IntroReveal(
              animation: enter,
              start: .38 + i * .08,
              from: _textFrom[index],
              scale: _textScale[index],
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: lines[i],
              ),
            ),
        ],
      ),
    );
  }

  Widget _tag() => Text(
        scene.tag,
        textAlign: _align,
        style: const TextStyle(
          color: AppColors.brandColor,
          fontFamily: 'ReemKufi',
          fontSize: 11,
          letterSpacing: 4,
          fontWeight: FontWeight.w500,
        ),
      );

  Widget _title() {
    final size = mobile ? 38.0 : 76.0;
    return Text.rich(
      TextSpan(
        style: AppText.display(size, color: introText),
        children: [
          TextSpan(text: scene.title),
          if (scene.highlight != null)
            TextSpan(
              text: scene.highlight,
              style: AppText.display(size, color: introGold),
            ),
        ],
      ),
      textAlign: _align,
    );
  }

  Widget _description() => Text(
        scene.description,
        textAlign: _align,
        style: AppText.body(
          mobile ? 15 : 21,
          color: AppColors.brandColor,
        ),
      );

  Widget _quote() => Text(
        scene.quote!,
        textAlign: _align,
        style: AppText.display(mobile ? 16 : 22, color: AppColors.brandColor),
      );
}
