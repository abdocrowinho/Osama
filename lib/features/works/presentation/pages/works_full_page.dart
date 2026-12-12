import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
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
import 'package:osama_marble/core/widgets/lazy_photo.dart';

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
            itemBuilder: (context, item, index) => _WorkGridCard(
              item: item,
              onTap: () => context.read<WorksCubit>().onIntent(
                WorkOpened(item.number),
              ),
            ),
          );
        },
      );
}

class _WorkGridCard extends StatefulWidget {
  const _WorkGridCard({required this.item, required this.onTap});

  final WorkItem item;
  final VoidCallback onTap;

  @override
  State<_WorkGridCard> createState() => _WorkGridCardState();
}

class _WorkGridCardState extends State<_WorkGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered ? 1.035 : 1,
          duration: const Duration(milliseconds: 180),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: _hovered
                    ? const [BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8))]
                    : const [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  children: [
                    Expanded(
                      child: LazyPhoto(
                        url: widget.item.imageUrl,
                        cacheWidth: 900,
                        cacheHeight: 900,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          widget.item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
