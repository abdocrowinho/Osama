import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_board_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';

class WorkCollage extends StatefulWidget {
  const WorkCollage({super.key, required this.items});

  final List<WorkItem> items;

  @override
  State<WorkCollage> createState() => _WorkCollageState();
}

class _WorkCollageState extends State<WorkCollage> {
  static const _mobileInitialCount = 8;
  static const _pinColors = <Color>[
    Color(0xFFD64545),
    Color(0xFF3F7FD1),
    Color(0xFFE0B13A),
    Color(0xFF3AA876),
    Color(0xFFC25FB0),
  ];

  int? _hoveredIndex;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final mobile = Layout.isMobile(context);
    final reduceMotion = Layout.reduceMotion(context);
    final count = _visibleCount(mobile);
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildLayout(context, constraints, mobile, reduceMotion, count),
    );
  }

  int _visibleCount(bool mobile) => mobile && !_showAll
      ? math.min(_mobileInitialCount, widget.items.length)
      : widget.items.length;

  Widget _buildLayout(
    BuildContext context,
    BoxConstraints constraints,
    bool mobile,
    bool reduceMotion,
    int count,
  ) {
    final boardWidth = constraints.maxWidth;
    final boardHeight = boardWidth * _boardHeightFactor(mobile);
    final cardWidth = _cardWidth(boardWidth, mobile);
    final imageHeight = mobile ? 82.0 : 104.0;
    final indices = _orderedIndices(count, mobile);
    return Column(
      children: [
        _board(context, indices, mobile, reduceMotion, boardWidth, boardHeight,
            cardWidth, imageHeight),
        if (mobile && widget.items.length > _mobileInitialCount)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: _moreButton(),
          ),
      ],
    );
  }

  double _boardHeightFactor(bool mobile) =>
      mobile ? (_showAll ? 3.3 : 1.75) : 1.05;

  double _cardWidth(double boardWidth, bool mobile) =>
      mobile ? boardWidth * .42 : (boardWidth * .13).clamp(124.0, 146.0).toDouble();

  List<int> _orderedIndices(int count, bool mobile) {
    final indices = List<int>.generate(count, (index) => index);
    if (_hoveredIndex != null && !mobile) {
      indices.remove(_hoveredIndex);
      indices.add(_hoveredIndex!);
    }
    return indices;
  }

  Widget _board(
    BuildContext context,
    List<int> indices,
    bool mobile,
    bool reduceMotion,
    double boardWidth,
    double boardHeight,
    double cardWidth,
    double imageHeight,
  ) =>
      Container(
        width: boardWidth,
        height: boardHeight,
        decoration: BoxDecoration(
          color: const Color(0xFF2B2523),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x26F3EFE8)),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final index in indices)
              _positionedCard(
                context: context,
                item: widget.items[index],
                index: index,
                mobile: mobile,
                reduceMotion: reduceMotion,
                boardWidth: boardWidth,
                boardHeight: boardHeight,
                cardWidth: cardWidth,
                imageHeight: imageHeight,
              ),
          ],
        ),
      );

  Widget _positionedCard({
    required BuildContext context,
    required WorkItem item,
    required int index,
    required bool mobile,
    required bool reduceMotion,
    required double boardWidth,
    required double boardHeight,
    required double cardWidth,
    required double imageHeight,
  }) {
    final position = _positionFor(index, mobile);
    return Positioned(
      left: boardWidth * position.left,
      top: boardHeight * position.top,
      width: cardWidth,
      child: WorkPolaroid(
        key: ValueKey(item.number),
        item: item,
        imageHeight: imageHeight,
        rotation: position.rotation,
        pinColor: _pinColors[index % _pinColors.length],
        revealDelay: Duration(milliseconds: index * 60),
        hovered: !mobile && _hoveredIndex == index && !reduceMotion,
        reduceMotion: reduceMotion,
        onHover: (hovered) => _updateHover(index, hovered, mobile, reduceMotion),
        onTap: () => context
            .read<WorksCubit>()
            .onIntent(WorkOpened(item.number)),
      ),
    );
  }

  void _updateHover(int index, bool hovered, bool mobile, bool reduceMotion) {
    if (mobile || reduceMotion) return;
    if (hovered) {
      setState(() => _hoveredIndex = index);
    } else if (_hoveredIndex == index) {
      setState(() => _hoveredIndex = null);
    }
  }

  WorkBoardPosition _positionFor(int index, bool mobile) {
    final positions = mobile
        ? (_showAll
            ? expandedMobileWorkBoardLayout
            : compactMobileWorkBoardLayout)
        : desktopWorkBoardLayout;
    if (index < positions.length) return positions[index];
    final base = desktopWorkBoardLayout[index % desktopWorkBoardLayout.length];
    final cycle = index ~/ desktopWorkBoardLayout.length;
    return WorkBoardPosition(
      (base.left + cycle * .037) % .86,
      (base.top + cycle * .047) % .87,
      base.rotation * (cycle.isEven ? 1 : -1),
    );
  }

  Widget _moreButton() => GestureDetector(
        onTap: () => setState(() => _showAll = !_showAll),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFC9A96A)),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
            child: Text(
              _showAll ? 'عرض أقل' : 'شاهد المزيد',
              style: const TextStyle(
                color: Color(0xFFC9A96A),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
}
