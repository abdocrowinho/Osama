import 'package:flutter/material.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:visibility_detector/visibility_detector.dart';

class WorkPolaroid extends StatefulWidget {
  const WorkPolaroid({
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
  State<WorkPolaroid> createState() => _WorkPolaroidState();
}

class _WorkPolaroidState extends State<WorkPolaroid> {
  final Key _visibilityKey = UniqueKey();
  bool _revealed = false;
  bool _revealScheduled = false;

  Future<void> _reveal(VisibilityInfo info) async {
    if (widget.reduceMotion ||
        _revealed ||
        _revealScheduled ||
        info.visibleFraction < .04) {
      return;
    }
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
                  colors: [
                    Color.lerp(color, Colors.white, .42)!,
                    color,
                    Color.lerp(color, Colors.black, .28)!,
                  ],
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
