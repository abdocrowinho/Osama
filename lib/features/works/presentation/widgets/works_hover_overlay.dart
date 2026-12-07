import 'package:flutter/material.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_threads_painter.dart';

class WorksHoverOverlay extends StatelessWidget {
  const WorksHoverOverlay({
    super.key,
    required this.item,
    required this.index,
    required this.layout,
    required this.showPin,
    required this.onTap,
  });

  final WorkItem item;
  final int index;
  final WorksLayoutResult layout;
  final bool showPin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final center = layout.centers[index];
    return Positioned(
      key: ValueKey('hover-${item.number}'),
      left: center.x - layout.cardWidth / 2,
      top: center.y - layout.cardHeight / 2,
      width: layout.cardWidth,
      child: IgnorePointer(
        child: WorkPolaroid(
          item: item,
          width: layout.cardWidth,
          rotation: 0,
          pinColor: workThreadColors[index % workThreadColors.length],
          interactive: true,
          hoverEnabled: false,
          forceHovered: true,
          showPin: showPin,
          onTap: onTap,
        ),
      ),
    );
  }
}
