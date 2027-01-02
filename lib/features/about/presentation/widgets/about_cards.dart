import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'marble_text_card.dart';

class GalalaAboutCard extends StatefulWidget {
  const GalalaAboutCard({super.key, required this.content});
  final MarbleTextContent content;

  @override
  State<GalalaAboutCard> createState() => _GalalaAboutCardState();
}

class _GalalaAboutCardState extends State<GalalaAboutCard>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _breath;
  bool _entrancePlayed = false;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _entrance.addStatusListener(_handleEntranceStatus);
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBreath();
  }

  void _handleEntranceStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _entrancePlayed = true;
  }

  void _syncBreath() {
    if (Layout.reduceMotion(context)) {
      _entrance.stop();
      _entrance.value = 1;
      _breath.stop();
      _breath.value = 0;
    } else if (!_visible) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  void _onVisibility(VisibilityInfo info) {
    if (!mounted) return;
    _visible = info.visibleFraction > 0;
    _syncBreath();
    if (info.visibleFraction < .14) return;
    if (Layout.reduceMotion(context)) {
      _entrance.value = 1;
    } else if (!_entrancePlayed && !_entrance.isAnimating) {
      _entrance.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Layout.reduceMotion(context);
    return VisibilityDetector(
      key: const ValueKey('galala-about-card-visibility'),
      onVisibilityChanged: _onVisibility,
      child: AnimatedBuilder(
        animation: Listenable.merge([_entrance, _breath]),
        child: RepaintBoundary(
          child: MarbleTextCard(
            kind: MarbleCardKind.about,
            content: widget.content,
          ),
        ),
        builder: (context, child) {
          final t = reduce ? 1.0 : Curves.easeOutCubic.transform(_entrance.value);
          final scale = reduce ? 1.0 : 1 + .01 * _breath.value;
          return RepaintBoundary(
            child: Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(reduce ? 0 : 72 * (1 - t), 0),
                child: Transform.rotate(
                  angle: 5 * math.pi / 180,
                  child: Transform.scale(scale: scale, child: child),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CalacattaAboutCard extends StatefulWidget {
  const CalacattaAboutCard({
    super.key,
    required this.content,
    this.anchorKey,
    this.flag,
  });

  final MarbleTextContent content;
  final GlobalKey? anchorKey;
  final Widget? flag;

  @override
  State<CalacattaAboutCard> createState() => _CalacattaAboutCardState();
}

class _CalacattaAboutCardState extends State<CalacattaAboutCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
      value: .5,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBreath();
  }

  void _syncBreath() {
    if (Layout.reduceMotion(context)) {
      _breath.stop();
      _breath.value = .5;
    } else if (!_visible) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  void _onVisibility(VisibilityInfo info) {
    if (!mounted) return;
    _visible = info.visibleFraction > 0;
    _syncBreath();
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Layout.reduceMotion(context);
    return VisibilityDetector(
      key: const ValueKey('calacatta-about-card-visibility'),
      onVisibilityChanged: _onVisibility,
      child: AnimatedBuilder(
        animation: _breath,
        child: RepaintBoundary(
          child: MarbleTextCard(
            kind: MarbleCardKind.england,
            content: widget.content,
            anchorKey: widget.anchorKey,
            overlay: widget.flag,
          ),
        ),
        builder: (context, child) => RepaintBoundary(
          child: Transform.rotate(
            angle: -5 * math.pi / 180,
            child: Transform.scale(
              scale: reduce ? 1 : 1 + .01 * _breath.value,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
