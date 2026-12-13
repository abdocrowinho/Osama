import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/widgets/responsive_sliver_grid.dart';
import 'package:osama_marble/core/widgets/segmented_chips.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/core/widgets/site_scaffold.dart';
import 'package:osama_marble/core/widgets/standalone_heading_slot.dart';
import 'package:osama_marble/features/marble_catalog/domain/entities/marble_item.dart';
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_cubit.dart';
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_state.dart';
import 'package:osama_marble/features/marble_catalog/presentation/widgets/marble_catalog_section.dart';

class MarbleCatalogFullPage extends StatelessWidget {
  const MarbleCatalogFullPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => MarbleCatalogCubit(
          serviceLocator(),
          loadAll: true,
        )..load(),
        child: SiteScaffold(
          section: SiteSection.marbleCatalog,
          slivers: [
            SliverToBoxAdapter(
              child: StandaloneHeadingSlot(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeading(
                      number: '٠٧',
                      label: 'كتالوج الخامات',
                      title: 'اختار الرخام المناسب',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'اكتشف أنواع الرخام ومميزاتها والأسعار المنشورة.',
                      style: AppText.body(14, color: context.palette.muted),
                    ),
                  ],
                ),
              ),
            ),
            const _MarbleFilters(),
            const _MarbleItemsGrid(),
          ],
        ),
      );
}

class _MarbleFilters extends StatelessWidget {
  const _MarbleFilters();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarbleCatalogCubit, MarbleCatalogState>(
        builder: (context, state) => SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedChips<MarbleOrigin>(
                items: const [
                  SegmentedChipItem(label: 'الكل', value: MarbleOrigin.all),
                  SegmentedChipItem(label: 'محلي', value: MarbleOrigin.local),
                  SegmentedChipItem(label: 'مستورد', value: MarbleOrigin.imported),
                ],
                selectedValue: state.origin,
                onSelected: context.read<MarbleCatalogCubit>().setOrigin,
              ),
              const SizedBox(height: 12),
              TextField(
                textDirection: TextDirection.rtl,
                onChanged: context.read<MarbleCatalogCubit>().setQuery,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم الرخام...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: context.palette.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _MarbleItemsGrid extends StatelessWidget {
  const _MarbleItemsGrid();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<MarbleCatalogCubit, MarbleCatalogState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(36),
                child: Center(
                  child: state.loading
                      ? const CircularProgressIndicator()
                      : Text(
                          state.error ?? 'مفيش أنواع مطابقة.',
                          style: AppText.body(
                            14,
                            color: context.palette.muted,
                          ),
                        ),
                ),
              ),
            );
          }
          return ResponsiveSliverGrid<MarbleItem>(
            items: state.items,
            childAspectRatio: 0.74,
            itemBuilder: (context, item, index) => MarbleCatalogCard(
              item: item,
              onInquire: MarbleCatalogSection.inquire,
            ),
          );
        },
      );
}
