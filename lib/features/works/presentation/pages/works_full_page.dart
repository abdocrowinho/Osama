import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/media_grid_card.dart';
import 'package:osama_marble/core/widgets/responsive_sliver_grid.dart';
import 'package:osama_marble/core/widgets/segmented_chips.dart';
import 'package:osama_marble/core/widgets/site_scaffold.dart';
import 'package:osama_marble/core/widgets/standalone_heading_slot.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_heading.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/lightbox.dart';

class WorksFullPage extends StatelessWidget {
  const WorksFullPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => WorksCubit(
          serviceLocator(),
          serviceLocator(),
          loadAll: true,
        ),
        child: SiteScaffold(
          section: SiteSection.works,
          overlay: const Lightbox(),
          slivers: [
            SliverToBoxAdapter(
              child: StandaloneHeadingSlot(
                child: SizedBox(
                  width: double.infinity,
                  child: WorksHeading(
                    width: MediaQuery.sizeOf(context).width,
                  ),
                ),
              ),
            ),
            const _WorksFilters(),
            const _WorksSliverGrid(),
          ],
        ),
      );
}

class _WorksFilters extends StatelessWidget {
  const _WorksFilters();

  /// A phone gets more air around the chips: closer to the heading and
  /// further from the grid than on a wide screen.
  bool _mobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < Layout.mobileBreakpoint;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: BlocBuilder<WorksCubit, WorksState>(
          builder: (context, state) => Padding(
            padding: EdgeInsets.only(
              top: _mobile(context) ? 28 : 18,
              bottom: _mobile(context) ? 18 : 8,
            ),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: SegmentedChips<WorksInstallationType>(
                items: const [
                  SegmentedChipItem(
                    label: 'الكل',
                    value: WorksInstallationType.all,
                  ),
                  SegmentedChipItem(
                    label: 'جدران',
                    value: WorksInstallationType.walls,
                  ),
                  SegmentedChipItem(
                    label: 'سلالم',
                    value: WorksInstallationType.stairs,
                  ),
                  SegmentedChipItem(
                    label: 'حمامات',
                    value: WorksInstallationType.bathrooms,
                  ),
                  SegmentedChipItem(
                    label: 'مدافئ',
                    value: WorksInstallationType.fireplaces,
                  ),
                  SegmentedChipItem(
                    label: 'شلالات',
                    value: WorksInstallationType.waterfalls,
                  ),
                  SegmentedChipItem(
                    label: 'أخرى',
                    value: WorksInstallationType.other,
                  ),
                ],
                selectedValue: state.selectedType,
                onSelected: (type) => context
                    .read<WorksCubit>()
                    .onIntent(WorkInstallationTypeSelected(type)),
              ),
            ),
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (state.status == WorksStatus.error)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.error ?? 'مش قادرين نحمل الأعمال دلوقتي.',
                      ),
                    ),
                    TextButton(
                      onPressed: () => context
                          .read<WorksCubit>()
                          .onIntent(const WorksRetryRequested()),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
          ],
          ),
          ),
        ),
      );
}

class _WorksSliverGrid extends StatelessWidget {
  const _WorksSliverGrid();

  @override
  Widget build(BuildContext context) => BlocBuilder<WorksCubit, WorksState>(
        builder: (context, state) {
          if (state.works.isEmpty) {
            if (state.status == WorksStatus.loaded) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('مفيش أعمال في التصنيف ده حالياً.')),
                ),
              );
            }
            if (state.status == WorksStatus.error) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('تعذر تحميل الأعمال.')),
                ),
              );
            }
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          return ResponsiveSliverGrid<WorkItem>(
            items: state.works,
            childAspectRatio: 0.82,
            itemBuilder: (context, item, index) => MediaGridCard(
              imageUrl: item.imageUrl,
              title: item.title,
              onTap: () => context.read<WorksCubit>().onIntent(
                WorkOpened(item.number),
              ),
            ),
          );
        },
      );
}
