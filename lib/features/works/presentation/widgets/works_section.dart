import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_stage.dart';
import 'package:osama_marble/features/works/presentation/pages/works_full_page.dart';

class WorksSection extends StatelessWidget {
  const WorksSection({super.key, this.fullPage = false});

  final bool fullPage;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorksCubit, WorksState>(
        builder: (context, state) => Column(
          children: [
            WorksStage(items: state.works),
            if (!fullPage)
              Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Center(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const WorksFullPage()),
                    ),
                    icon: const Icon(Icons.arrow_back, size: 17),
                    label: const Text('شاهد المزيد'),
                  ),
                ),
              ),
          ],
        ),
      );
}
