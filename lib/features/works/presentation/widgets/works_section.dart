import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/constants/home_preview.dart';
import 'package:osama_marble/core/widgets/segmented_chips.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_stage.dart';
import 'package:osama_marble/features/works/presentation/pages/works_full_page.dart';

class WorksSection extends StatelessWidget {
  const WorksSection({super.key, this.fullPage = false});

  final bool fullPage;

  @override
  Widget build(BuildContext context) => BlocBuilder<WorksCubit, WorksState>(
        builder: (context, state) => ColoredBox(
          color: context.palette.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WorksStage(
                items: state.works.take(homePreviewItemCount).toList(),
                filter: _filterControls(context, state),
              ),
              if (!fullPage) _moreButton(context),
            ],
          ),
        ),
      );

  Widget _filterControls(BuildContext context, WorksState state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _installationChips(context, state),
          _filterStatus(context, state),
        ],
      );

  Widget _installationChips(BuildContext context, WorksState state) =>
      Directionality(
        textDirection: TextDirection.rtl,
        child: SegmentedChips<WorksInstallationType>(
          items: const [
            SegmentedChipItem(label: 'الكل', value: WorksInstallationType.all),
            SegmentedChipItem(label: 'جدران', value: WorksInstallationType.walls),
            SegmentedChipItem(label: 'سلالم', value: WorksInstallationType.stairs),
            SegmentedChipItem(label: 'حمامات', value: WorksInstallationType.bathrooms),
            SegmentedChipItem(label: 'مدافئ', value: WorksInstallationType.fireplaces),
            SegmentedChipItem(label: 'شلالات', value: WorksInstallationType.waterfalls),
            SegmentedChipItem(label: 'أخرى', value: WorksInstallationType.other),
          ],
          selectedValue: state.selectedType,
          onSelected: (type) => context
              .read<WorksCubit>()
              .onIntent(WorkInstallationTypeSelected(type)),
        ),
      );

  Widget _filterStatus(BuildContext context, WorksState state) {
    final indicators = <Widget>[];
    if (state.isLoading) {
      indicators.add(const Padding(
        padding: EdgeInsets.only(top: 10),
        child: LinearProgressIndicator(minHeight: 2),
      ));
    }
    if (state.status == WorksStatus.error) {
      indicators.add(_filterError(context, state));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: indicators,
    );
  }

  Widget _filterError(BuildContext context, WorksState state) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                state.error ?? 'مش قادرين نحمل الأعمال دلوقتي.',
                style: TextStyle(color: context.palette.textSecondary),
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
      );

  Widget _moreButton(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 30, 16, 48),
        child: Center(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WorksFullPage(),
              ),
            ),
            icon: const Icon(Icons.arrow_back, size: 17),
            label: const Text('شاهد المزيد'),
          ),
        ),
      );
}
