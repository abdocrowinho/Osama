import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';

class WorkCollage extends StatelessWidget {
  const WorkCollage({super.key, required this.items});

  final List<WorkItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 3 : 2;
        const gap = 14.0;
        final width =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: width,
                child: _WorkCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _WorkCard extends StatefulWidget {
  const _WorkCard({required this.item});

  final WorkItem item;

  @override
  State<_WorkCard> createState() => _WorkCardState();
}

class _WorkCardState extends State<_WorkCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context
            .read<WorksCubit>()
            .onIntent(WorkOpened(widget.item.number)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered ? palette.brass : palette.hairline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1.28,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LazyPhoto(asset: Assets.work(widget.item.number)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    arabicNumber(widget.item.number),
                    style: AppText.label(color: palette.brass),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(13, color: palette.textSecondary),
                    ),
                  ),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 14,
                    color: palette.muted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
