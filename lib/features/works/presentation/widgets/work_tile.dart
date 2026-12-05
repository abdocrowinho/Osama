// One photo with a slow zoom on hover; tapping opens the lightbox.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_section.dart';

class WorkTile extends StatefulWidget {
  const WorkTile({super.key, required this.item});

  final WorkItem item;

  @override
  State<WorkTile> createState() => _WorkTileState();
}

class _WorkTileState extends State<WorkTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () =>
            context.read<WorksCubit>().onIntent(WorkOpened(item.number)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: item.aspectRatio,
              child: ClipRect(
                child: AnimatedScale(
                  scale: _hovered ? 1.04 : 1,
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  child: Image.asset(Assets.work(item.number),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity),
                ),
              ),
            ),
            WorkCaption(text: '${arabicNumber(item.number)}  ${item.title}'),
          ],
        ),
      ),
    );
  }
}
