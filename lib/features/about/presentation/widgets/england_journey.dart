import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'about_cards.dart';
import 'england_flag.dart';
import 'england_route_painter.dart';
import 'england_route_text.dart';
import 'experience_count.dart';
import 'marble_text_card.dart';

class EnglandJourney extends StatefulWidget {
  const EnglandJourney({
    super.key,
    required this.galalaContent,
    required this.content,
  });

  final MarbleTextContent galalaContent;
  final MarbleTextContent content;

  @override
  State<EnglandJourney> createState() => _EnglandJourneyState();
}

class _EnglandJourneyState extends State<EnglandJourney>
    with SingleTickerProviderStateMixin {
  final _routeKey = GlobalKey();
  final _destinationKey = GlobalKey();
  final EnglandRouteText _routeText = EnglandRouteText();
  final EnglandRouteYear _routeYear = EnglandRouteYear();
  late final AnimationController _controller;
  Offset? _destination;
  bool _reduceMotion = false;
  bool _aboutVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = Layout.reduceMotion(context);
    if (_reduceMotion) _controller.value = 1;
  }

  void _onVisibility(VisibilityInfo info) {
    final isVisible = info.visibleFraction >= .08;
    if (_aboutVisible != isVisible) {
      setState(() => _aboutVisible = isVisible);
    }
    if (!isVisible) return;
    if (_reduceMotion) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && !_controller.isCompleted) {
      _controller.forward(from: 0);
    }
  }

  void _measureDestination() {
    final anchor = _destinationKey.currentContext?.findRenderObject();
    final route = _routeKey.currentContext?.findRenderObject();
    if (anchor is! RenderBox || route is! RenderBox) return;
    final point = route.globalToLocal(anchor.localToGlobal(Offset.zero));
    if (_destination == null || (_destination! - point).distance > 1) {
      if (mounted) setState(() => _destination = point);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return VisibilityDetector(
      key: const ValueKey('england-journey-visibility'),
      onVisibilityChanged: _onVisibility,
      child: TickerMode(
        enabled: _aboutVisible,
        child: mobile ? _buildMobile() : _buildDesktop(),
      ),
    );
  }

  Widget _buildMobile() => Column(
        children: [
          GalalaAboutCard(content: widget.galalaContent),
          const SizedBox(height: 14),
          const ExperienceCount(),
          const SizedBox(height: 2),
          SizedBox(
            height: 262,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) => _routeLayer(
                constraints.biggest,
                Offset(constraints.maxWidth * .5, 0),
                mobile: true,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Transform.scale(
            scale: .94,
            child: _destinationCard(mobile: true),
          ),
        ],
      );

  Widget _buildDesktop() => SizedBox(
        height: 700,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _measureDestination());
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: _routeLayer(
                    constraints.biggest,
                    Offset(constraints.maxWidth - 340, 460 * .28),
                    mobile: false,
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  width: 340,
                  child: GalalaAboutCard(content: widget.galalaContent),
                ),
                const Positioned(
                  top: 480,
                  right: 0,
                  child: ExperienceCount(),
                ),
                Positioned(
                  top: 150,
                  left: 0,
                  width: 340,
                  child: _destinationCard(mobile: false),
                ),
              ],
            );
          },
        ),
      );

  Widget _routeLayer(Size size, Offset start, {required bool mobile}) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDestination());
    return Container(
      key: _routeKey,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: size,
          painter: EnglandRoutePainter(
            start: start,
            end: _destination ??
                Offset(size.width * (mobile ? .5 : .25), mobile ? size.height : 150),
            progress: _reduceMotion
                ? 1
                : (_controller.value / .7).clamp(0.0, 1.0).toDouble(),
            mobile: mobile,
            accent: context.palette.brass,
            routeText: _routeText,
            routeYear: _routeYear,
            captionAccent: context.palette.isDark
                ? const Color(0xFFE8E8E8)
                : const Color(0xFF3A3D42),
            captionInk: context.palette.isDark
                ? context.palette.textPrimary
                : const Color(0xFF23291F),
            captionOutline: context.palette.surface,
          ),
        ),
      ),
    );
  }

  Widget _destinationCard({required bool mobile}) {
    return AnimatedBuilder(
      animation: _controller,
      child: CalacattaAboutCard(
        content: widget.content,
        anchorKey: _destinationKey,
        flag: ScaleTransition(
          scale: _reduceMotion
              ? const AlwaysStoppedAnimation(1)
              : CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(.8, 1, curve: Curves.easeOutBack),
                ),
          alignment: Alignment.bottomCenter,
          child: Transform.rotate(
            angle: -40 * math.pi / 180,
            alignment: const Alignment(-.82, .72),
            child: const EnglandFlag(),
          ),
        ),
      ),
      builder: (context, child) {
        final t = _reduceMotion
            ? 1.0
            : Curves.easeOutCubic.transform(
                ((_controller.value - .62) / .38).clamp(0.0, 1.0).toDouble(),
              );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: _reduceMotion
                ? Offset.zero
                : mobile
                    ? Offset(0, 34 * (1 - t))
                    : Offset(-42 * (1 - t), 0),
            child: child,
          ),
        );
      },
    );
  }
}
