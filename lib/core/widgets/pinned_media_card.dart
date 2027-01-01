import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

/// Shared hanging-card shell used by photo and video items.
class PinnedMediaCard extends StatefulWidget {
  const PinnedMediaCard({
    super.key,
    required this.width,
    required this.rotation,
    required this.pinColor,
    required this.caption,
    required this.media,
    required this.onTap,
    this.showPin = true,
    this.hoverEnabled = true,
  });

  final double width;
  final double rotation;
  final Color pinColor;
  final String caption;
  final Widget media;
  final VoidCallback onTap;
  final bool showPin;
  final bool hoverEnabled;

  @override
  State<PinnedMediaCard> createState() => _PinnedMediaCardState();
}

class _PinnedMediaCardState extends State<PinnedMediaCard> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (widget.hoverEnabled && _hovered != value) {
      setState(() => _hovered = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final palette = context.palette;
    final dark = palette.isDark;
    final blur = MediaQuery.sizeOf(context).width < 640 ? 8.0 : 18.0;
    final hovered = _hovered && widget.hoverEnabled && !reduceMotion;
    final mediaWidth = widget.width - 24;
    final mediaHeight = mediaWidth * 4 / 5;

    return Transform.rotate(
      alignment: Alignment.topCenter,
      angle: widget.rotation * 3.141592653589793 / 180,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setHovered(true),
        onExit: (_) => _setHovered(false),
        child: AnimatedScale(
          alignment: Alignment.topCenter,
          scale: hovered ? 1.035 : 1,
          duration: Duration(milliseconds: reduceMotion ? 0 : 350),
          curve: Curves.easeOutCubic,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => _setHovered(true),
            onTapUp: (_) => _setHovered(false),
            onTapCancel: () => _setHovered(false),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: widget.width,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5B4632).withOpacity(hovered ? .22 : .13),
                        blurRadius: hovered ? 30 : 18,
                        offset: Offset(0, hovered ? 18 : 9),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                      child: Container(
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0x14FFFFFF)
                              : const Color(0x6BFFFFFF),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: dark
                                ? const Color(0x47FFFFFF)
                                : const Color(0xF2FFFFFF),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(19),
                              child: SizedBox(
                                width: mediaWidth,
                                height: mediaHeight,
                                child: widget.media,
                              ),
                            ),
                            SizedBox(
                              height: 34,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    widget.caption,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: dark
                                          ? palette.textPrimary
                                          : const Color(0xFF28231E),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.showPin) _GlossyPin(color: widget.pinColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlossyPin extends StatelessWidget {
  const _GlossyPin({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
        top: -8,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-.35, -.4),
              colors: [
                Color.lerp(color, Colors.white, .55)!,
                color,
                Color.lerp(color, Colors.black, .3)!,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(.42),
                blurRadius: 12,
                spreadRadius: 2,
              ),
              const BoxShadow(
                color: Color(0x55000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      );
}
