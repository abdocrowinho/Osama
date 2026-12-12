import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/constants/home_preview.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/pages/works_full_page.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_stage.dart';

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
              ),
              if (!fullPage) _moreButton(context),
            ],
          ),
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
