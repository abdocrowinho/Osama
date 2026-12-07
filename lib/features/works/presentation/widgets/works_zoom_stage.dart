import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_collage.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_title_overlay.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_wall_background.dart';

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
    final zoomProgress =
        _easeInOutCubic((progress / .75).clamp(0.0, 1.0).toDouble());
    final scale = .36 + (.64 * zoomProgress);
    final cameraX = math.sin(progress * math.pi) * size.width * .03;
    final cameraY = (1 - zoomProgress) * size.height * .012;
    final rotation = (1 - zoomProgress) * .5 * math.pi / 180;
    final interactive = progress >= .9;

    return WorksWallBackground(
      child: ClipRect(
        child: Transform.translate(
          offset: Offset(cameraX, cameraY),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: _scaledWallContent(interactive),
            ),
          ),
        ),
      ),
    );
  }

  Widget _scaledWallContent(bool interactive) => Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            ignoring: !interactive,
            child: WorkCollage(
              items: items,
              fullStage: true,
              reveal: progress > .05,
              interactive: interactive,
              showPins: true,
            ),
          ),
          WorksTitleOverlay(progress: 1, size: size),
        ],
      );

  double _easeInOutCubic(double value) => value < .5
      ? 4 * value * value * value
      : (1 - math.pow(-2 * value + 2, 3) / 2).toDouble();
}
