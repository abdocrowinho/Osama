import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_reveal.dart';

const _openingSlabs = ['indian_green', 'glala', 'galaxy', 'calacatta'];
const _closingSlabs = [
  'calacatta', 'galaxy', 'indian_green', 'honey_onyx', 'glala',
];
const _mobileSlabs = ['calacatta', 'galaxy'];

/// First and last slides: equal slabs on top, title underneath.
class IntroBookendScene extends StatelessWidget {
  const IntroBookendScene({
    super.key,
    required this.opening,
    required this.size,
    required this.cacheWidth,
    required this.enter,
  });

  final bool opening;
  final Size size;
  final int cacheWidth;
  final Animation<double> enter;

  bool get _mobile => size.width < 860;

  @override
  Widget build(BuildContext context) {
    final names = _mobile
        ? _mobileSlabs
        : (opening ? _openingSlabs : _closingSlabs);
    return Padding(
      padding: EdgeInsets.only(bottom: size.height * .1),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size.width * .84,
              height: size.height * .45,
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  for (var i = 0; i < names.length; i++) _slab(names[i], i),
                ],
              ),
            ),
            SizedBox(height: size.height * .03),
            _title(context),
          ],
        ),
      ),
    );
  }

  Widget _slab(String name, int slot) {
    final side = slot.isEven ? -1.0 : 1.0;
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: size.width * .006),
        child: IntroReveal(
          animation: enter,
          start: .1 + slot * .08,
          from: opening
              ? Offset(0, -size.height * .6)
              : Offset(side * size.width * .6, 0),
          angle: opening ? 0 : side * .14,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/webp/$name.webp',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              cacheWidth: cacheWidth,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(BuildContext context) {
    final style = AppText.display(_mobile ? 44 : 72, color: introText);
    return IntroReveal(
      animation: enter,
      start: .55,
      from: opening ? const Offset(0, 50) : Offset.zero,
      scale: opening ? 1 : .75,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              style: style,
              children: opening
                  ? const [TextSpan(text: 'أسامة غريب')]
                  : [
                      const TextSpan(text: 'الرخام..'),
                      TextSpan(text: 'فن', style: TextStyle(color: context.palette.brass)),
                    ],
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 8),
          Text(
            opening ? 'MARBLE · GRANITE · STONE' : 'OSAMA GHAREEB',
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: introGold,
              fontFamily: 'ReemKufi',
              fontSize: 12,
              letterSpacing: 5,
            ),
          ),
        ],
      ),
    );
  }
}
