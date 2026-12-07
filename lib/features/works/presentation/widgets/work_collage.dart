import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_board_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';

class WorkCollage extends StatelessWidget {
  const WorkCollage({
    super.key,
    required this.items,
    this.fullStage = false,
    this.reveal = true,
    this.interactive = true,
    this.showPins = true,
    this.showMobileMore = true,
    this.forceAll = false,
    this.boardRadius = 14,
    this.borderOpacity = .15,
  });

  final List<WorkItem> items;
  final bool fullStage;
  final bool reveal;
  final bool interactive;
  final bool showPins;
  final bool showMobileMore;
  final bool forceAll;
  final double boardRadius;
  final double borderOpacity;

  static const _mobileInitialCount = 8;
  static const _pinColors = <Color>[
    Color(0xFFD64545),
    Color(0xFF3F7FD1),
    Color(0xFFE0B13A),
    Color(0xFF3AA876),
    Color(0xFFC25FB0),
  ];

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final mobile = Layout.isMobile(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = _visibleCount(mobile);
        final width = constraints.maxWidth;
        final height = fullStage
            ? constraints.maxHeight
            : width * (mobile ? (forceAll ? 3.3 : 1.75) : 1.05);
        final cardWidth = mobile
            ? width * .42
            : (width * .17).clamp(170.0, 250.0).toDouble();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _board(
              context,
              count,
              mobile,
              width,
              height,
              cardWidth,
              fullStage,
            ),
            if (!fullStage && mobile && showMobileMore &&
                items.length > _mobileInitialCount)
              const SizedBox(height: 18),
          ],
        );
      },
    );
  }

  int _visibleCount(bool mobile) => mobile && !forceAll
      ? math.min(_mobileInitialCount, items.length)
      : items.length;

  Widget _board(
    BuildContext context,
    int count,
    bool mobile,
    double width,
    double height,
    double cardWidth,
    bool fill,
  ) {
    final imageHeight = mobile ? 82.0 : 104.0;
    return Container(
      width: fill ? double.infinity : width,
      height: height,
      clipBehavior: Clip.none,
      decoration: BoxDecoration(
        color: const Color(0xFF2B2523),
        borderRadius: BorderRadius.circular(boardRadius),
        border: Border.all(
          color: const Color(0x26F3EFE8).withValues(alpha: borderOpacity),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < count; index++)
            _positionedCard(
              context,
              index,
              mobile,
              width,
              height,
              cardWidth,
              imageHeight,
            ),
        ],
      ),
    );
  }

  Widget _positionedCard(
    BuildContext context,
    int index,
    bool mobile,
    double boardWidth,
    double boardHeight,
    double cardWidth,
    double imageHeight,
  ) {
    final position = _positionFor(index, mobile);
    final item = items[index];
    return Positioned(
      key: ValueKey(item.number),
      left: boardWidth * position.left,
      top: boardHeight * position.top,
      width: cardWidth,
      child: WorkPolaroid(
        item: item,
        imageHeight: imageHeight,
        rotation: position.rotation,
        pinColor: _pinColors[index % _pinColors.length],
        revealDelay: Duration(milliseconds: index * 60),
        reveal: reveal,
        interactive: interactive,
        showPin: showPins,
        hoverScale: 1.25,
        onTap: () => context
            .read<WorksCubit>()
            .onIntent(WorkOpened(item.number)),
      ),
    );
  }

  WorkBoardPosition _positionFor(int index, bool mobile) {
    final positions = mobile
        ? compactMobileWorkBoardLayout
        : desktopWorkBoardLayout;
    if (index < positions.length) return positions[index];
    final base = positions[index % positions.length];
    final cycle = index ~/ positions.length;
    return WorkBoardPosition(
      (base.left + cycle * .037) % .78,
      (base.top + cycle * .047) % .82,
      base.rotation * (cycle.isEven ? 1 : -1),
    );
  }
}
