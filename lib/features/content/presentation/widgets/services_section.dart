// Services as a typographic list. On wide screens a photo follows the row
// under the pointer; on phones each row carries its own photo.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';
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
      color: AppColors.paper,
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
                const SizedBox(height: 56),
                if (mobile || items.isEmpty)
                  list
                else
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 6, child: list),
                    const SizedBox(width: 80),
                    Expanded(
                      flex: 4,
                      child: _Preview(item: items[_hovered % items.length]),
                    ),
                  ]),
                const SizedBox(height: 64),
                Reveal(
                  delay: const Duration(milliseconds: 200),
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
        aspectRatio: 4 / 5,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 600),
          child: Image.asset(
            Assets.work(item.photoNumber),
            key: ValueKey(item.photoNumber),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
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
            delay: Duration(milliseconds: 80 * i),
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
          padding: const EdgeInsets.symmetric(vertical: 30),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.hairline)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showPhoto) ...[
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.asset(Assets.work(item.photoNumber),
                      fit: BoxFit.cover, width: double.infinity),
                ),
                const SizedBox(height: 20),
              ],
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 56,
                  child: Text(arabicNumber(index + 1),
                      style: AppText.label(color: AppColors.brass)),
                ),
                Expanded(child: _ServiceText(item: item)),
              ]),
            ],
          ),
        ),
      );
}

class _ServiceText extends StatelessWidget {
  const _ServiceText({required this.item});
  final ServiceItem item;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title,
              style: AppText.display(Layout.isMobile(context) ? 28 : 38)),
          const SizedBox(height: 8),
          Text(item.description,
              style: AppText.body(16, color: AppColors.stone)),
        ],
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
      padding: const EdgeInsets.only(top: 36),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('نعمل في كل عناصر المكان',
              style: AppText.label(color: AppColors.brass)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [for (final item in items) _ScopeChip(label: item)],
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
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.ivory,
          border: Border.all(color: AppColors.hairline),
        ),
        child: Text(label, style: AppText.body(15)),
      );
}
