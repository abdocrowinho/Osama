import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';

/// A lightweight, reusable image card for standalone media grids.
class MediaGridCard extends StatefulWidget {
  const MediaGridCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.badge,
    this.showPlayIcon = false,
    required this.onTap,
    this.hoverEnabled = true,
  });

  final String? imageUrl;
  final String title;
  final String? subtitle;
  final String? badge;
  final bool showPlayIcon;
  final VoidCallback onTap;
  final bool hoverEnabled;

  @override
  State<MediaGridCard> createState() => _MediaGridCardState();
}

class _MediaGridCardState extends State<MediaGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: widget.hoverEnabled ? (_) => _setHovered(true) : null,
        onExit: widget.hoverEnabled ? (_) => _setHovered(false) : null,
        child: AnimatedScale(
          scale: _hovered && widget.hoverEnabled ? 1.035 : 1,
          duration: const Duration(milliseconds: 180),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: _hovered && widget.hoverEnabled
                    ? const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ]
                    : const [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Expanded(child: _image()),
                    _caption(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  Widget _image() => Stack(
        fit: StackFit.expand,
        children: [
          LazyPhoto(
            url: widget.imageUrl,
            cacheWidth: 900,
            cacheHeight: 900,
          ),
          if (widget.showPlayIcon)
            const Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xCC1B1A18),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Color(0xFFF1EDE5),
                    size: 28,
                  ),
                ),
              ),
            ),
          if (widget.badge case final badge?)
            Positioned(
              top: 8,
              right: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xCC1B1A18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFF1EDE5),
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

  Widget _caption(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (widget.subtitle case final subtitle?)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.palette.muted,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      );
}
