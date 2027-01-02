import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/lazy_network_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_photo.dart';
import 'package:visibility_detector/visibility_detector.dart';

class WorksMarqueeStrip extends StatefulWidget {
  const WorksMarqueeStrip({
    required this.items,
    required this.direction,
  });

  final List<WorkItem> items;
  final int direction;

  @override
  State<WorksMarqueeStrip> createState() => WorksMarqueeStripState();
}

class WorksMarqueeStripState extends State<WorksMarqueeStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  bool _visible = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..addStatusListener(_onMotionStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _onVisibility(VisibilityInfo info) {
    _visible = info.visibleFraction > .02;
    _syncMotion();
  }

  void _onMotionStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _motion.value = 0;
    if (_visible && !_hovered && !Layout.reduceMotion(context)) {
      _motion.forward();
    }
  }

  void _syncMotion() {
    if (!_visible || _hovered || Layout.reduceMotion(context)) {
      _motion.stop(canceled: false);
      return;
    }
    if (!_motion.isAnimating) _motion.forward();
  }

  void _onHover(bool value) {
    _hovered = value;
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant WorksMarqueeStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) _motion.value = 0;
  }

  @override
  void dispose() {
    _motion.removeStatusListener(_onMotionStatus);
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final cardWidth = mobile ? 190.0 : 250.0;
    final cardHeight = mobile ? 184.0 : 220.0;
    final gap = mobile ? 14.0 : 20.0;
    final cycleWidth = widget.items.length * (cardWidth + gap);

    return VisibilityDetector(
      key: ValueKey('works-marquee-${widget.direction}'),
      onVisibilityChanged: _onVisibility,
      child: MouseRegion(
        onEnter: (_) => _onHover(true),
        onExit: (_) => _onHover(false),
        child: RepaintBoundary(
          child: SizedBox(
          height: cardHeight + 14,
          width: double.infinity,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, _) {
                final progress = _motion.value;
                final dx = widget.direction > 0
                    ? (progress - 1) * cycleWidth
                    : -progress * cycleWidth;
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: Row(
                    children: [
                      for (var copy = 0; copy < 2; copy++)
                        for (final item in widget.items)
                          Padding(
                            padding: EdgeInsetsDirectional.only(end: gap),
                            child: _WorkMarqueeCard(
                              item: item,
                              width: cardWidth,
                              height: cardHeight,
                              preloadUrls: widget.items
                                  .skip(widget.items.indexOf(item) + 1)
                                  .map((next) => next.imageUrl ?? '')
                                  .where((url) => url.isNotEmpty)
                                  .take(2)
                                  .toList(),
                            ),
                          ),
                    ],
                  ),
                );
              },
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _WorkMarqueeCard extends StatefulWidget {
  const _WorkMarqueeCard({
    required this.item,
    required this.width,
    required this.height,
    required this.preloadUrls,
  });

  final WorkItem item;
  final double width;
  final double height;
  final List<String> preloadUrls;

  @override
  State<_WorkMarqueeCard> createState() => _WorkMarqueeCardState();
}

class _WorkMarqueeCardState extends State<_WorkMarqueeCard> {
  bool _hovered = false;

  Widget _workImage() {
    final url = widget.item.imageUrl;
    if (url == null || url.isEmpty) {
      return WorkPhoto(number: widget.item.number, fit: BoxFit.cover);
    }
    return LazyNetworkPhoto(
      url: url,
      cacheWidth: 640,
      fit: BoxFit.cover,
      preloadUrls: widget.preloadUrls,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.read<WorksCubit>().onIntent(
              WorkOpened(widget.item.number),
            ),
        child: Transform.rotate(
          angle: -2 * math.pi / 180,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: const Cubic(.22, 1, .36, 1),
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _hovered ? palette.brass : palette.hairline,
                width: _hovered ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.heroBackground.withValues(alpha: .14),
                  blurRadius: _hovered ? 24 : 12,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered ? 1.1 : 1,
                  duration: const Duration(milliseconds: 500),
                  curve: const Cubic(.22, 1, .36, 1),
                  child: _workImage(),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: palette.heroBackground.withValues(alpha: .76),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: palette.heroText.withValues(alpha: .16),
                        ),
                      ),
                      child: Text(
                        widget.item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label(color: palette.heroText),
                      ),
                    ),
                  ),
                ),
              ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

