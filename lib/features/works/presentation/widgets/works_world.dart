import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';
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
        child: ValueListenableBuilder<int?>(
          valueListenable: hoveredIndex,
          builder: (context, hovered, _) => Stack(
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
              ..._cardsInPaintOrder(context, hovered),
            ],
          ),
        ),
      );

  List<Widget> _cardsInPaintOrder(BuildContext context, int? hovered) {
    final cards = <Widget>[];
    for (var index = 0; index < items.length; index++) {
      if (index != hovered) cards.add(_positionedCard(context, index));
    }
    if (hovered != null && hovered >= 0 && hovered < items.length) {
      cards.add(_positionedCard(context, hovered));
    }
    return cards;
  }

  Widget _positionedCard(BuildContext context, int index) {
    final item = items[index];
    final center = layout.centers[index];
    final cardWidth =
        index < layout.widths.length ? layout.widths[index] : layout.cardWidth;
    final cardHeight =
        index < layout.heights.length ? layout.heights[index] : layout.cardHeight;
    return Positioned(
      key: ValueKey(item.number),
      left: center.x - cardWidth / 2,
      top: center.y - cardHeight / 2,
      width: cardWidth,
      child: WorkPolaroid(
        key: ValueKey('polaroid-${item.number}'),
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