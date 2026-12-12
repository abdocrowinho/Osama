import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/widgets/responsive_sliver_grid.dart';
import 'package:osama_marble/core/widgets/site_scaffold.dart';
import 'package:osama_marble/features/works/data/repositories/works_repository_impl.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/lightbox.dart';
import 'package:osama_marble/core/widgets/media_grid_card.dart';

class WorksFullPage extends StatelessWidget {
  const WorksFullPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) {
          final repository = WorksRepositoryImpl();
          return WorksCubit(
            GetWorks(repository),
            const StepWorkSelection(),
            loadAll: true,
          );
        },
        child: SiteScaffold(
          section: SiteSection.works,
          overlay: const Lightbox(),
          slivers: const [
            SliverToBoxAdapter(
              child: Text('كل الأعمال', style: TextStyle(fontSize: 28)),
            ),
            _WorksSliverGrid(),
          ],
        ),
      );
}

class _WorksSliverGrid extends StatelessWidget {
  const _WorksSliverGrid();

  @override
  Widget build(BuildContext context) => BlocBuilder<WorksCubit, WorksState>(
        builder: (context, state) {
          if (state.works.isEmpty) {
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

