import 'package:flutter/material.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorkPolaroid extends StatefulWidget {
  const WorkPolaroid({
    super.key,
    required this.item,
    required this.imageHeight,
    required this.rotation,
    required this.pinColor,
    required this.revealDelay,
    required this.reveal,
    required this.revealImmediately,
    required this.interactive,
    required this.showPin,
    required this.hoverScale,
    required this.onTap,
  });

  final WorkItem item;
  final double imageHeight;
  final double rotation;
  final Color pinColor;
  final Duration revealDelay;
  final bool reveal;
  final bool revealImmediately;
  final bool interactive;
  final bool showPin;
  final double hoverScale;
  final VoidCallback onTap;

  @override
  State<WorkPolaroid> createState() => _WorkPolaroidState();
}

class _WorkPolaroidState extends State<WorkPolaroid> {
  bool _revealed = false;
  bool _revealScheduled = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    debugPrint('WorkPolaroid init: ${widget.item.number}');
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant WorkPolaroid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reveal && !oldWidget.reveal) _scheduleReveal();
    if (!widget.interactive && _hovered) _hovered = false;
  }

  void _scheduleReveal() {
    if (!widget.reveal || _revealed || _revealScheduled) return;
    _revealScheduled = true;
    Future<void>.delayed(widget.revealDelay, () {
      if (mounted) setState(() => _revealed = true);
    });
  }

  void _setHovered(bool value) {
    if (_hovered == value || !widget.interactive) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _revealed || widget.revealImmediately;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 350),
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, -.22),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        child: AnimatedRotation(
          turns: visible ? 0 : 10 / 360,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          child: widget.showPin
              ? _Pin(color: widget.pinColor, child: _polaroid(visible))
              : _polaroid(visible),
        ),
      ),
    );
  }

  Widget _polaroid(bool visible) => IgnorePointer(
        ignoring: !widget.interactive || !visible,
        child: AnimatedScale(
          scale: _hovered ? widget.hoverScale : 1,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: AnimatedRotation(
            turns: _hovered ? 0 : widget.rotation / 360,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => _setHovered(true),
              onExit: (_) => _setHovered(false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                child: _cardSurface(),
              ),
            ),
          ),
        ),
      );

  Widget _cardSurface() => AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: const Color(0xFFF3EFE8),
          boxShadow: [
            BoxShadow(
              color: const Color(0x73000000),
              blurRadius: _hovered ? 30 : 14,
              offset: Offset(0, _hovered ? 18 : 6),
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
      );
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
