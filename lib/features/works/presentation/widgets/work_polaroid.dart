import 'package:flutter/material.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/core/widgets/pinned_media_card.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorkPolaroid extends StatelessWidget {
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
  Widget build(BuildContext context) => PinnedMediaCard(
        width: width,
        rotation: rotation,
        pinColor: pinColor,
        caption: item.title,
        showPin: showPin,
        hoverEnabled: interactive && hoverEnabled,
        onTap: onTap,
        media: LazyPhoto(url: item.imageUrl, fit: BoxFit.cover),
      );
}
