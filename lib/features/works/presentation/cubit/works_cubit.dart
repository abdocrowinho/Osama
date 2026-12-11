// Gallery logic. Loading and stepping live in use cases.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

class WorksCubit extends MviCubit<WorksIntent, WorksState, Never> {
  WorksCubit(this._getWorks, this._step)
      : super(const WorksState()) {
    onIntent(const WorksStarted());
  }

  final GetWorks _getWorks;
  final StepWorkSelection _step;

  /// Swaps the grid over to the photos the endpoint serves. A failure at any
  /// step leaves what is already on screen.
  Future<void> _hydrate() async {
    final cached = await _getWorks.cached();
    if (cached != null && !isClosed) emit(state.withWorks(cached.take(10).toList()));
    try {
      final live = await _getWorks.fetch();
      if (!isClosed) emit(state.withWorks(live));
    } catch (_) {
      // Keep the bundled or cached list; the grid never goes empty.
    }
  }

  @override
  void onIntent(WorksIntent intent) {
    switch (intent) {
      case WorksStarted():
        // The bundled list paints first, then the cache, then the endpoint.
        emit(WorksState(works: _getWorks()));
        _hydrate();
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
