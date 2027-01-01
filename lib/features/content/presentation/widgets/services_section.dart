import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_photo.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/content/presentation/state/content_state.dart';

class ServicesSection extends StatefulWidget {
  const ServicesSection({super.key});

  @override
  State<ServicesSection> createState() => _ServicesSectionState();
}

class _ServicesSectionState extends State<ServicesSection> {
  int _hovered = 0;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Container(
      color: Colors.transparent,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: PageWidth(
        child: BlocBuilder<ContentCubit, ContentState>(
          builder: (context, state) {
            final items = state.content.services;
            final list = _ServiceList(
              items: items,
              showPhotos: mobile,
              onHover: (i) => setState(() => _hovered = i),
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Reveal(
                  child: SectionHeading(
                    number: '٠٢',
                    label: 'خدماتنا',
                    title: 'من الحجر إلى التسليم',
                  ),
                ),
                const SizedBox(height: 28),
                if (mobile || items.isEmpty)
                  list
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: list),
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 4,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 310),
                          child: _Preview(item: items[_hovered % items.length]),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 30),
                Reveal(
                  delay: const Duration(milliseconds: 160),
                  child: _ScopeStrip(items: state.content.scope),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.item});
  final ServiceItem item;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1.18,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: WorkPhoto(
              number: item.photoNumber,
              key: ValueKey(item.photoNumber),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      );
}

class _ServiceList extends StatelessWidget {
  const _ServiceList({
    required this.items,
    required this.showPhotos,
    required this.onHover,
  });

  final List<ServiceItem> items;
  final bool showPhotos;
  final ValueChanged<int> onHover;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < items.length; i++)
          Reveal(
            delay: Duration(milliseconds: 50 * i),
            child: _ServiceRow(
              index: i,
              item: items[i],
              showPhoto: showPhotos,
              onHover: onHover,
            ),
          ),
      ]);
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.index,
    required this.item,
    required this.showPhoto,
    required this.onHover,
  });

  final int index;
  final ServiceItem item;
  final bool showPhoto;
  final ValueChanged<int> onHover;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => onHover(index),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.palette.hairline)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  arabicNumber(index + 1),
                  style: AppText.label(color: context.palette.brass),
                ),
              ),
              Expanded(
                child: Text(
                  item.title,
                  style: AppText.body(
                    21,
                    color: context.palette.textPrimary,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
              if (showPhoto) ...[
                const SizedBox(width: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 76,
                    height: 62,
                    child: WorkPhoto(
                      number: item.photoNumber,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class _ScopeStrip extends StatelessWidget {
  const _ScopeStrip({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نعمل في كل عناصر المكان',
            style: AppText.label(color: context.palette.muted),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items) _ScopeChip(label: item),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: context.palette.hairline),
        ),
        child: Text(
          label,
          style: AppText.body(13, color: context.palette.textSecondary),
        ),
      );
}
