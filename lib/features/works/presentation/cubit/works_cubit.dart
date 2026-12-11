// Gallery logic. Loading and stepping live in use cases.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

class WorksCubit extends MviCubit<WorksIntent, WorksState, Never> {
  WorksCubit(this._getWorks, this._step, {bool loadAll = false})
      : _loadAll = loadAll,
        super(const WorksState()) {
    onIntent(const WorksStarted());
  }

  final GetWorks _getWorks;
  final StepWorkSelection _step;
  final bool _loadAll;

  Future<void> _hydrate() async {
    if (!_loadAll) {
      try {
        final cached = await _getWorks.cached();
        if (cached != null && !isClosed) emit(state.withWorks(cached.take(10).toList()));
      } catch (_) {
        // A cache failure must not block the ordered network request.
      }
    }
    try {
      final live = _loadAll
          ? await _getWorks.fetch(limit: null, persistCache: false)
          : await HomeRequestSequence.works(_getWorks.fetch);
      if (!isClosed) emit(state.withWorks(_loadAll ? live : live.take(10).toList()));
    } catch (_) {
      // The bundled or cached list remains visible; the next homepage
      // request is still released by HomeRequestSequence.
    }
  }

  @override
  Future<void> close() {
    if (_loadAll) {
      emit(const WorksState());
      _getWorks.dispose();
    }
    return super.close();
  }

  @override
  void onIntent(WorksIntent intent) {
    switch (intent) {
      case WorksStarted():
        emit(WorksState(works: _loadAll ? const [] : _getWorks().take(10).toList()));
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
          current: current,
          delta: delta,
          count: state.works.length,
        )));
    }
  }
}
