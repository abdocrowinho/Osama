import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';

class GalalaAboutCard extends StatefulWidget {
  const GalalaAboutCard({super.key, required this.paragraph});
  final String paragraph;

  @override
  State<GalalaAboutCard> createState() => _GalalaAboutCardState();
}

class _GalalaAboutCardState extends State<GalalaAboutCard>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _breath;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
      value: 0,
    )..repeat(reverse: true);
  }

  void _onVisibility(VisibilityInfo info) {
    final visible = info.visibleFraction >= .14;
    if (visible == _visible) return;
    setState(() => _visible = visible);
    if (visible && !Layout.reduceMotion(context)) {
      _entrance.forward(from: 0);
    } else {
      _entrance.value = visible ? 1 : 0;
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
        child: _GalalaSurface(paragraph: widget.paragraph),
        builder: (context, child) {
          final t = reduce ? 1.0 : Curves.easeOutCubic.transform(_entrance.value);
          final scale = reduce ? 1.0 : 1 + .022 * _breath.value;
          return RepaintBoundary(
            child: Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(reduce ? 0 : 72 * (1 - t), 0),
                child: Transform.rotate(
                  angle: 7 * math.pi / 180,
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

class _GalalaSurface extends StatelessWidget {
  const _GalalaSurface({required this.paragraph});
  final String paragraph;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: mobile ? 270 : 340),
        child: SizedBox(
          height: mobile ? 390 : 460,
          width: double.infinity,
          child: Material(
            elevation: 14,
            shadowColor: Colors.black.withValues(alpha: .24),
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/images/glala.png', fit: BoxFit.cover),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: mobile ? 19 : 30,
                    vertical: mobile ? 23 : 34,
                  ),
                  child: Center(
                    child: Text(
                      paragraph,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: AppText.body(
                        mobile ? 13 : 15,
                        color: Colors.black,
                        weight: FontWeight.bold,
                      ).copyWith(height: mobile ? 1.65 : 1.8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CalacattaAboutCard extends StatefulWidget {
  const CalacattaAboutCard({super.key, required this.paragraph});
  final String paragraph;

  @override
  State<CalacattaAboutCard> createState() => _CalacattaAboutCardState();
}

class _CalacattaAboutCardState extends State<CalacattaAboutCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
      value: .5,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final reduce = Layout.reduceMotion(context);
    return AnimatedBuilder(
      animation: _breath,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: mobile ? 270 : 340),
          child: SizedBox(
            height: mobile ? 390 : 460,
            width: double.infinity,
            child: Material(
              elevation: 14,
              shadowColor: Colors.black.withValues(alpha: .24),
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/calacatta.png', fit: BoxFit.cover),
                  Padding(
                    padding: EdgeInsets.all(mobile ? 20 : 30),
                    child: Center(
                      child: Text(
                        widget.paragraph,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: AppText.body(
                          mobile ? 13 : 15,
                          color: Colors.black,
                          weight: FontWeight.bold,
                        ).copyWith(height: mobile ? 1.65 : 1.8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      builder: (context, child) => RepaintBoundary(
        child: Transform.rotate(
          angle: -7 * math.pi / 180,
          child: Transform.scale(
            scale: reduce ? 1 : 1 + .022 * _breath.value,
            child: child,
          ),
        ),
      ),
    );
  }
}
