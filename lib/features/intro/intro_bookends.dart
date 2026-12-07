import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/intro/intro_math.dart';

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
    required bool live,
  }) {
    final mobile = _isMobileSize(size);
    final indexes = mobile ? [3, 2] : [0, 1, 2, 3];
    final rowWidth = size.width * .88;
    final rowHeight = size.height * (mobile ? .40 : .62);
    final gap = rowWidth * (mobile ? .035 : .012);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: rowWidth,
          height: rowHeight,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              for (var slot = 0; slot < indexes.length; slot++)
                _openingSlab(indexes[slot], slot, indexes.length, size, cacheWidth, exit,
                  reduceMotion, live: live, gap: gap),
            ]),
          ),
        ),
        SizedBox(height: size.height * .035),
        _openingTitle(size, exit, reduceMotion, live),
      ]),
    );
  }

  static Widget _openingSlab(
    int imageIndex,
    int slot,
    int count,
    Size size,
    int cacheWidth,
    ValueListenable<double> exit,
    bool reduceMotion, {
    required bool live,
    required double gap,
  }) => Expanded(
    child: Padding(
      padding: EdgeInsets.only(right: slot == count - 1 ? 0 : gap),
      child: ValueListenableBuilder<double>(
        valueListenable: exit,
        builder: (context, value, child) => Transform.translate(
          offset: Offset((slot.isEven ? -1 : 1) * size.width * .18 * value, 0),
          child: Opacity(opacity: 1 - value * .35, child: child),
        ),
        child: _DelayedSlideIn(
          delay: Duration(milliseconds: slot * 170),
          offset: Offset(0, -size.height * .7),
          reduceMotion: reduceMotion,
          active: live,
          child: _slab(_openingImages[imageIndex], cacheWidth),
        ),
      ),
    ),
  );

  static Widget _openingTitle(Size size, ValueListenable<double> exit, bool reduceMotion, bool live) =>
      ValueListenableBuilder<double>(
        valueListenable: exit,
        builder: (context, value, child) => Opacity(
          opacity: 1 - value,
          child: Transform.translate(offset: Offset(0, -value * 28), child: child),
        ),
        child: _DelayedSlideIn(
          delay: const Duration(milliseconds: 1450),
          offset: const Offset(0, 24),
          reduceMotion: reduceMotion,
          active: live,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('أسامة غريب', textAlign: TextAlign.center,
              style: AppText.display(_isMobileSize(size) ? 48 : 76, color: introText)),
            const SizedBox(height: 10),
            const Text('MARBLE · GRANITE · STONE', textAlign: TextAlign.center,
              style: TextStyle(color: introGold, fontFamily: 'Plex', fontSize: 12, letterSpacing: 5)),
          ]),
        ),
      );

  static Widget closing({
    required Size size,
    required int cacheWidth,
    required ValueListenable<double> progress,
    required bool reduceMotion,
  }) {
    final mobile = _isMobileSize(size);
    final indexes = mobile ? [0, 1] : [0, 1, 2, 3, 4];
    final rowWidth = size.width * .88;
    final rowHeight = size.height * (mobile ? .40 : .62);
    final gap = rowWidth * (mobile ? .035 : .012);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: rowWidth,
          height: rowHeight,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              for (var slot = 0; slot < indexes.length; slot++)
                _closingSlab(indexes[slot], slot, size, cacheWidth, progress,
                  reduceMotion, gap: gap, count: indexes.length),
            ]),
          ),
        ),
        SizedBox(height: size.height * .035),
        _closingTitle(size, progress, reduceMotion),
      ]),
    );
  }

  static Widget _closingSlab(
    int imageIndex,
    int slot,
    Size size,
    int cacheWidth,
    ValueListenable<double> progress,
    bool reduceMotion, {
    required double gap,
    required int count,
  }) => Expanded(
    child: Padding(
      padding: EdgeInsets.only(right: slot == count - 1 ? 0 : gap),
      child: ValueListenableBuilder<double>(
        valueListenable: progress,
        child: _slab(_closingImages[imageIndex], cacheWidth),
        builder: (context, value, child) {
          final direction = slot.isEven ? -1.0 : 1.0;
          final enter = reduceMotion ? 1.0 : easeInOutCubic(clamp01(value));
          return Transform.translate(
            offset: Offset(direction * size.width * .95 * (1 - enter), 0),
            child: Transform.rotate(
              angle: reduceMotion ? 0 : direction * 8 * mathPiOver180 * (1 - enter),
              child: Opacity(opacity: .98, child: child),
            ),
          );
        },
      ),
    ),
  );

  static Widget _closingTitle(Size size, ValueListenable<double> progress, bool reduceMotion) =>
      ValueListenableBuilder<double>(
        valueListenable: progress,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          RichText(
            textDirection: TextDirection.rtl,
            text: TextSpan(
              style: AppText.display(_isMobileSize(size) ? 48 : 76, color: introText),
              children: const [
                TextSpan(text: 'الرخام… '),
                TextSpan(text: 'فن', style: TextStyle(color: introGold)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text('OSAMA GHAREEB', textAlign: TextAlign.center,
            style: TextStyle(color: introGold, fontFamily: 'Plex', fontSize: 12, letterSpacing: 6)),
        ]),
        builder: (context, value, child) => Opacity(
          opacity: reduceMotion ? 1 : easeInOutCubic(clamp01((value - .38) / .62)),
          child: Transform.translate(
            offset: Offset(0, reduceMotion ? 0 : 22 * (1 - value)),
            child: child,
          ),
        ),
      );

  static Widget _slab(String asset, int cacheWidth) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: DecoratedBox(
      decoration: const BoxDecoration(boxShadow: [
        BoxShadow(color: Color(0x99000000), blurRadius: 28, offset: Offset(0, 16)),
      ]),
      child: SizedBox.expand(
        child: Image.asset(asset, fit: BoxFit.cover, cacheWidth: cacheWidth,
          filterQuality: FilterQuality.medium, gaplessPlayback: true),
      ),
    ),
  );
}

class _DelayedSlideIn extends StatefulWidget {
  const _DelayedSlideIn({required this.child, required this.delay, required this.offset, required this.reduceMotion, this.active = true});
  final Widget child;
  final Duration delay;
  final Offset offset;
  final bool reduceMotion;
  final bool active;

  @override
  State<_DelayedSlideIn> createState() => _DelayedSlideInState();
}

class _DelayedSlideInState extends State<_DelayedSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    if (widget.reduceMotion) {
      _controller.value = 1;
    } else if (widget.active) {
      _schedule();
    }
  }

  void _schedule() {
    _delay?.cancel();
    _delay = Timer(widget.delay, () {
      if (mounted && widget.active) _controller.forward(from: 0);
    });
  }

  @override
  void didUpdateWidget(covariant _DelayedSlideIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && !oldWidget.reduceMotion) {
      _delay?.cancel();
      _controller.stop();
      _controller.value = 1;
    } else if (!widget.reduceMotion && oldWidget.reduceMotion) {
      _controller.reset();
      if (widget.active) _schedule();
    }
    if (!widget.active && oldWidget.active) {
      _delay?.cancel();
      _controller.stop();
      _controller.reset();
    } else if (widget.active && !oldWidget.active && !widget.reduceMotion) {
      _controller.reset();
      _schedule();
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final value = Curves.easeOutCubic.transform(_controller.value);
      return Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset.lerp(widget.offset, Offset.zero, value)!, child: child),
      );
    },
  );
}

bool _isMobileSize(Size size) => size.width < 860;

const double mathPiOver180 = 0.017453292519943295;
