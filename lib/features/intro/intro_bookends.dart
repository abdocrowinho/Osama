import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_delayed_reveal.dart';

class IntroBookends {
  static const _openingImages = [
    'assets/images/indian_green.png',
    'assets/images/glala.png',
    'assets/images/galaxy.png',
    'assets/images/calacatta.png',
  ];

  static const _closingImages = [
    'assets/images/calacatta.png',
    'assets/images/galaxy.png',
    'assets/images/indian_green.png',
    'assets/images/honey_onyx.png',
    'assets/images/glala.png',
  ];

  static Widget opening({
    required Size size,
    required int cacheWidth,
    required ValueListenable<double> exit,
    required bool reduceMotion,
  }) => Stack(children: [
    for (var i = 0; i < _openingImages.length; i++)
      _openingMarble(i, size, cacheWidth, exit, reduceMotion),
    _openingTitle(size, cacheWidth, exit, reduceMotion),
  ]);

  static Widget _openingMarble(
    int index,
    Size size,
    int cacheWidth,
    ValueListenable<double> exit,
    bool reduceMotion,
  ) {
    final height = size.height * (_isMobileSize(size) ? .5 : .78);
    final width = height * .75;
    final side = index.isEven ? -1.0 : 1.0;
    final travel = side * size.width * .32;
    final angle = side * 7 * mathPiOver180;
    final image = RepaintBoundary(
      child: Image.asset(_openingImages[index], fit: BoxFit.contain,
        cacheWidth: cacheWidth, filterQuality: FilterQuality.medium, gaplessPlayback: true),
    );
    return Positioned(
      left: size.width * (.10 + index * .22),
      top: (size.height - height) / 2,
      width: width,
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion ? 0 : -size.height * 1.2, end: 0),
        duration: Duration(milliseconds: reduceMotion ? 0 : 1500 + index * 150),
        curve: Curves.easeOutCubic,
        builder: (context, y, child) => ValueListenableBuilder<double>(
          valueListenable: exit,
          child: child,
          builder: (context, value, imageChild) {
            final spread = easeInOutCubic(clamp01(value));
            return Transform.translate(
              offset: Offset(reduceMotion ? 0 : travel * spread, y),
              child: Transform.rotate(
                angle: reduceMotion ? 0 : angle * spread,
                child: Opacity(
                  opacity: reduceMotion ? .55 : .55 * (1 - spread * .6),
                  child: imageChild,
                ),
              ),
            );
          },
        ),
        child: image,
      ),
    );
  }

  static Widget _openingTitle(
    Size size,
    int cacheWidth,
    ValueListenable<double> exit,
    bool reduceMotion,
  ) {
    final letters = _openingLetters(reduceMotion);
    final content = SizedBox(
      width: size.width * .92,
      child: RepaintBoundary(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: letters),
            ),
          ),
          const SizedBox(height: 14),
          IntroDelayedReveal(
            delay: const Duration(milliseconds: 1200),
            duration: const Duration(milliseconds: 450),
            reduceMotion: reduceMotion,
            child: const Text(
              'MARBLE · GRANITE · STONE',
              textAlign: TextAlign.center,
              style: TextStyle(color: introGold, fontFamily: 'Plex', fontSize: 12, letterSpacing: 8),
            ),
          ),
        ],
      )),
    );
    return Center(
      child: ValueListenableBuilder<double>(
        valueListenable: exit,
        child: content,
        builder: (context, value, child) => Opacity(
          opacity: 1 - value,
          child: Transform.translate(offset: Offset(0, -value * 40), child: child),
        ),
      ),
    );
  }

  static List<Widget> _openingLetters(bool reduceMotion) {
    const name = 'OSAMA GHAREEB';
    return [
      for (var i = 0; i < name.length; i++)
        IntroDelayedReveal(
          key: ValueKey('opening-letter-$i'),
          delay: Duration(milliseconds: reduceMotion ? 0 : i * 70),
          duration: const Duration(milliseconds: 1000),
          beginY: 60,
          reduceMotion: reduceMotion,
          child: Text(
            name[i],
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 150,
              letterSpacing: 8,
              color: introText,
              height: 1,
            ),
          ),
        ),
    ];
  }

  static Widget closing({
    required Size size,
    required int cacheWidth,
    required ValueListenable<double> progress,
    required bool reduceMotion,
  }) {
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RichText(
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: AppText.display(_isMobileSize(size) ? 56 : 110, color: introText),
            children: const [
              TextSpan(text: 'الرخام… '),
              TextSpan(text: 'فن', style: TextStyle(color: introGold)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text('OSAMA GHAREEB', style: TextStyle(
          color: introGold, fontFamily: 'Plex', fontSize: 12, letterSpacing: 8,
        )),
      ],
    );
    return Stack(children: [
      for (var i = 0; i < _closingImages.length; i++)
        _closingMarble(i, size, cacheWidth, progress, reduceMotion),
      Center(
        child: ValueListenableBuilder<double>(
          valueListenable: progress,
          child: RepaintBoundary(child: text),
          builder: (context, value, child) => Opacity(
            opacity: reduceMotion ? 1 : easeInOutCubic(clamp01((value - .43) / .57)),
            child: child,
          ),
        ),
      ),
    ]);
  }

  static Widget _closingMarble(
    int index,
    Size size,
    int cacheWidth,
    ValueListenable<double> progress,
    bool reduceMotion,
  ) {
    final direction = index.isEven ? -1.0 : 1.0;
    final width = size.width * .22;
    final height = size.height * .72;
    final left = size.width * (index * .19);
    return Positioned(
      left: left,
      top: (size.height - height) / 2,
      width: width,
      height: height,
      child: ValueListenableBuilder<double>(
        valueListenable: progress,
        child: RepaintBoundary(child: Image.asset(_closingImages[index],
          fit: BoxFit.contain, cacheWidth: cacheWidth, filterQuality: FilterQuality.medium, gaplessPlayback: true)),
        builder: (context, value, child) {
          final enter = reduceMotion ? 1.0 : easeInOutCubic(clamp01(value));
          return Transform.translate(
            offset: Offset(reduceMotion ? 0 : direction * size.width * 1.1 * (1 - enter), 0),
            child: Transform.rotate(
              angle: reduceMotion ? 0 : direction * 10 * mathPiOver180 * (1 - enter),
              child: Opacity(opacity: .5, child: child),
            ),
          );
        },
      ),
    );
  }
}

bool _isMobileSize(Size size) => size.width < 860;

const double mathPiOver180 = 0.017453292519943295;
