import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_stage.dart';

class WorksSection extends StatelessWidget {
  const WorksSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorksCubit, WorksState>(
        builder: (context, state) => WorksStage(items: state.works),
      );
}
