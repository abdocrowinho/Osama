import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/data/repositories/works_repository_impl.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_section.dart';

class WorksFullPage extends StatelessWidget {
  const WorksFullPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('كل الأعمال')),
        body: SingleChildScrollView(
          child: BlocProvider(
            create: (_) {
              final repository = WorksRepositoryImpl();
              return WorksCubit(
                GetWorks(repository),
                const StepWorkSelection(),
                loadAll: true,
              );
            },
            child: const WorksSection(fullPage: true),
          ),
        ),
      );
}
