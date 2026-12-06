import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_board_layout.dart';
import 'package:visibility_detector/visibility_detector.dart';

class WorkCollage extends StatefulWidget {
  const WorkCollage({super.key, required this.items});

  final List<WorkItem> items;

  @override
  State<WorkCollage> createState() => _WorkCollageState();
}

class _WorkCollageState extends State<WorkCollage> {
  static const _mobileInitialCount = 8;
  int? _hoveredIndex;
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final mobile = Layout.isMobile(context);
    final reduceMotion = Layout.reduceMotion(context);
    final count = mobile && !_showAll
        ? math.min(_mobileInitialCount, widget.items.length)
        : widget.items.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth = constraints.maxWidth;
        final boardHeight = boardWidth *
            (mobile ? (_showAll ? 3.3 : 1.75) : 1.05);
        final cardWidth = mobile ? boardWidth * .42 : (boardWidth * .13).clamp(124.0, 146.0).toDouble();
        final imageHeight = mobile ? 82.0 : 104.0;
        final indices = List<int>.generate(count, (index) => index);
        if (_hoveredIndex != null && !mobile) {
          indices.remove(_hoveredIndex);
          indices.add(_hoveredIndex!);
        }

        return Column(
          children: [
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
            ),
            if (mobile && widget.items.length > _mobileInitialCount)
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: _moreButton(),
              ),
          ],
        );
      },
    );
  }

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
      child: _BoardPolaroid(
        key: ValueKey(item.number),
        item: item,
        imageHeight: imageHeight,
        rotation: position.rotation,
        pinColor: _pinColors[index % _pinColors.length],
        revealDelay: Duration(milliseconds: index * 60),
        hovered: !mobile && _hoveredIndex == index && !reduceMotion,
        reduceMotion: reduceMotion,
        onHover: (hovered) {
          if (mobile || reduceMotion) return;
          if (hovered) {
            setState(() => _hoveredIndex = index);
          } else if (_hoveredIndex == index) {
            setState(() => _hoveredIndex = null);
          }
        },
        onTap: () => context
            .read<WorksCubit>()
            .onIntent(WorkOpened(item.number)),
      ),
    );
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

  static const _pinColors = <Color>[
    Color(0xFFD64545),
    Color(0xFF3F7FD1),
    Color(0xFFE0B13A),
    Color(0xFF3AA876),
    Color(0xFFC25FB0),
  ];
}

class _BoardPolaroid extends StatefulWidget {
  const _BoardPolaroid({
    super.key,
    required this.item,
    required this.imageHeight,
    required this.rotation,
    required this.pinColor,
    required this.revealDelay,
    required this.hovered,
    required this.reduceMotion,
    required this.onHover,
    required this.onTap,
  });

  final WorkItem item;
  final double imageHeight;
  final double rotation;
  final Color pinColor;
  final Duration revealDelay;
  final bool hovered;
  final bool reduceMotion;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  @override
  State<_BoardPolaroid> createState() => _BoardPolaroidState();
}

class _BoardPolaroidState extends State<_BoardPolaroid> {
  final Key _visibilityKey = UniqueKey();
  bool _revealed = false;
  bool _revealScheduled = false;

  Future<void> _reveal(VisibilityInfo info) async {
    if (widget.reduceMotion || _revealed || _revealScheduled || info.visibleFraction < .04) return;
    _revealScheduled = true;
    await Future<void>.delayed(widget.revealDelay);
    if (mounted) setState(() => _revealed = true);
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.reduceMotion || _revealed;
    final rotation = widget.rotation / 360;
    final hover = widget.hovered && !widget.reduceMotion;
    final card = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => widget.onHover(true),
      onExit: (_) => widget.onHover(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: hover ? 1.35 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          child: AnimatedRotation(
            turns: hover ? 0 : rotation,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: const Color(0xFFF3EFE8),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0x73000000),
                    blurRadius: hover ? 30 : 14,
                    offset: Offset(0, hover ? 18 : 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: widget.imageHeight,
                    child: LazyPhoto(asset: Assets.work(widget.item.number)),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      widget.item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1B1A18),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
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

    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: _reveal,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        child: AnimatedSlide(
          offset: visible
              ? Offset.zero
              : Offset(0, -40 / (widget.imageHeight + 50)),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          child: AnimatedRotation(
            turns: visible ? 0 : 10 / 360,
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            child: _Pin(color: widget.pinColor, child: card),
          ),
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          child,
          Positioned(
            top: -5.5,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-.35, -.4),
                  colors: [Color.lerp(color, Colors.white, .42)!, color, Color.lerp(color, Colors.black, .28)!],
                  stops: const [0, .48, 1],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 3,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}
