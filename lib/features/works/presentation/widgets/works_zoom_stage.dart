import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_collage.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_title_overlay.dart';

class WorksZoomStage extends StatelessWidget {
  const WorksZoomStage({
    super.key,
    required this.items,
    required this.progress,
    required this.size,
  });

  final List<WorkItem> items;
  final double progress;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final zoomProgress = _easeInOutCubic((progress / .75).clamp(0.0, 1.0));
    final scale = .36 + (.64 * zoomProgress);
    final cameraX = math.sin(progress * math.pi) * size.width * .03;
    final cameraY = (1 - zoomProgress) * size.height * .012;
    final rotation = (1 - zoomProgress) * .5 * math.pi / 180;
    final interactive = progress >= .9;

    return ColoredBox(
      color: const Color(0xFF2B2523),
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(
              offset: Offset(cameraX, cameraY),
              child: Transform.rotate(
                angle: rotation,
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.center,
                  child: WorkCollage(
                    items: items,
                    fullStage: true,
                    reveal: progress > .05,
                    interactive: interactive,
                    showPins: true,
                    showMobileMore: false,
                    boardRadius: 14 * (1 - zoomProgress),
                    borderOpacity: .15 * (1 - zoomProgress),
                  ),
                ),
              ),
            ),
            _topScrim(zoomProgress, size.height),
            WorksTitleOverlay(progress: zoomProgress, size: size),
            if (!interactive)
              const Positioned.fill(
                child: IgnorePointer(child: ColoredBox(color: Colors.transparent)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _topScrim(double progress, double height) => Positioned(
        top: 0,
        left: 0,
        right: 0,
        height: height * .48,
        child: IgnorePointer(
          child: Opacity(
            opacity: .6 * progress,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0C0B0A),
                    Color(0x000C0B0A),
                  ],
                  stops: [0, 1],
                ),
              ),
            ),
          ),
        ),
      );

  double _easeInOutCubic(double value) => value < .5
      ? 4 * value * value * value
      : 1 - math.pow(-2 * value + 2, 3) / 2;
}
