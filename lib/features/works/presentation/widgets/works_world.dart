import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_hover_overlay.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_threads_painter.dart';

class WorksWorld extends StatelessWidget {
  const WorksWorld({
    super.key,
    required this.items,
    required this.layout,
    required this.mobile,
    required this.reduceMotion,
    required this.progress,
    required this.hoveredIndex,
    required this.onHoverChanged,
  });

  final List<WorkItem> items;
  final WorksLayoutResult layout;
  final bool mobile;
  final bool reduceMotion;
  final ValueListenable<double> progress;
  final ValueListenable<int?> hoveredIndex;
  final ValueChanged<int?> onHoverChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: layout.worldWidth,
        height: layout.worldHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: WorksThreadsPainter(
                  layout: layout,
                  progress: progress,
                  mobile: mobile,
                ),
              ),
            ),
            for (var index = 0; index < items.length; index++)
              _positionedCard(context, index),
            ValueListenableBuilder<int?>(
              valueListenable: hoveredIndex,
              builder: (context, index, _) => index == null
                  ? const SizedBox.shrink()
                  : WorksHoverOverlay(
                      item: items[index],
                      index: index,
                      layout: layout,
                      showPin: !reduceMotion,
                      onTap: () => _open(context, items[index]),
                    ),
            ),
          ],
        ),
      );

  Widget _positionedCard(BuildContext context, int index) {
    final item = items[index];
    final center = layout.centers[index];
    return Positioned(
      key: ValueKey(item.number),
      left: center.x - layout.cardWidth / 2,
      top: center.y - layout.cardHeight / 2,
      width: layout.cardWidth,
      child: WorkPolaroid(
        item: item,
        width: layout.cardWidth,
        rotation: layout.rotations[index],
        pinColor: workThreadColors[index % workThreadColors.length],
        interactive: true,
        hoverEnabled: !mobile,
        showPin: !reduceMotion,
        onHoverChanged: (hovered) =>
            onHoverChanged(hovered ? index : null),
        onTap: () => _open(context, item),
      ),
    );
  }

  void _open(BuildContext context, WorkItem item) {
    context.read<WorksCubit>().onIntent(WorkOpened(item.number));
  }
}
