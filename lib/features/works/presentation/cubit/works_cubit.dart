// Gallery logic. Row building and stepping live in use cases.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/works/domain/usecases/build_work_rows.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

class WorksCubit extends MviCubit<WorksIntent, WorksState, Never> {
  WorksCubit(this._getWorks, this._buildRows, this._step)
      : super(const WorksState()) {
    onIntent(const WorksStarted());
  }

  final GetWorks _getWorks;
  final BuildWorkRows _buildRows;
  final StepWorkSelection _step;

  @override
  void onIntent(WorksIntent intent) {
    switch (intent) {
      case WorksStarted():
        final works = _getWorks();
        emit(WorksState(works: works, rows: _buildRows(works)));
      case WorkOpened(:final number):
        final index = state.works.indexWhere((w) => w.number == number);
        emit(state.withSelection(index < 0 ? null : index));
      case WorkClosed():
        emit(state.withSelection(null));
      case WorkStepped(:final delta):
        final current = state.selectedIndex;
        if (current == null) return;
        emit(state.withSelection(_step(
            current: current, delta: delta, count: state.works.length)));
    }
  }
}
