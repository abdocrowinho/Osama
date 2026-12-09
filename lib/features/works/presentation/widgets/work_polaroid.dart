import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorkPolaroid extends StatefulWidget {
  const WorkPolaroid({
    super.key,
    required this.item,
    required this.width,
    required this.rotation,
    required this.pinColor,
    required this.interactive,
    required this.hoverEnabled,
    this.onHoverChanged,
    required this.showPin,
    required this.onTap,
  });

  final WorkItem item;
  final double width;
  final double rotation;
  final Color pinColor;
  final bool interactive;
  final bool hoverEnabled;
  final ValueChanged<bool>? onHoverChanged;
  final bool showPin;
  final VoidCallback onTap;

  @override
  State<WorkPolaroid> createState() => _WorkPolaroidState();
}

class _WorkPolaroidState extends State<WorkPolaroid> {
  final ValueNotifier<bool> _hovered = ValueNotifier(false);

  @override
  void didUpdateWidget(covariant WorkPolaroid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((!widget.interactive || !widget.hoverEnabled) && _hovered.value) {
      _hovered.value = false;
      widget.onHoverChanged?.call(false);
    }
  }

  @override
  void dispose() {
    _hovered.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (widget.interactive && widget.hoverEnabled && _hovered.value != value) {
      _hovered.value = value;
      widget.onHoverChanged?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: _hovered,
        builder: (context, hovered, _) => _rotatedCard(hovered),
      );

  Widget _rotatedCard(bool hovered) => Transform.rotate(
        alignment: Alignment.topCenter,
        angle: widget.rotation * math.pi / 180,
        child: MouseRegion(
          cursor: widget.interactive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: AnimatedRotation(
            alignment: Alignment.topCenter,
            turns: hovered ? -widget.rotation / 360 : 0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                AnimatedScale(
                  alignment: Alignment.topCenter,
                  scale: hovered ? 1.12 : 1,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTap,
                    child: _cardSurface(hovered),
                  ),
                ),
                if (widget.showPin) _Pin(color: widget.pinColor),
              ],
            ),
          ),
        ),
      );

  Widget _cardSurface(bool hovered) {
    final cardWidth = widget.width * widget.item.cardScale;
    final inset = widget.item.photoInset;
    final photoWidth = cardWidth - inset * 2;
    final photoHeight =
        photoWidth / (widget.item.frameAspect ?? 1.18);
    return AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        width: cardWidth,
        padding: EdgeInsets.fromLTRB(inset, inset, inset, 22),
        decoration: BoxDecoration(
          color: const Color(0xFFF1EDE5),
          boxShadow: [
            BoxShadow(
              color: hovered
                  ? const Color(0xA6000000)
                  : const Color(0x88000000),
              blurRadius: hovered ? 36 : 18,
              offset: Offset(0, hovered ? 22 : 8),
            ),
          ],
        ),
        child: SizedBox(
          height: photoHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: LazyPhoto(
                  asset: Assets.work(widget.item.number),
                  fit: widget.item.containPhoto
                      ? BoxFit.contain
                      : BoxFit.cover,
                  background: widget.item.containPhoto
                      ? const Color(0xFFF1EDE5)
                      : null,
                ),
              ),
              _caption(photoHeight),
            ],
          ),
        ),
      );
  }

  Widget _caption(double photoHeight) => Positioned(
        top: photoHeight + 2,
        left: 0,
        right: 0,
        height: 16,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF1B1A18),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
        top: -6,
        child: Container(
          width: 12,
          height: 12,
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
      );
}