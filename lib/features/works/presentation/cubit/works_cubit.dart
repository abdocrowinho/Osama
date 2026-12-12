// Gallery logic. Loading and stepping live in use cases.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

class WorksCubit extends MviCubit<WorksIntent, WorksState, Never> {
  WorksCubit(this._getWorks, this._step, {this.loadAll = false})
      : super(const WorksState()) {
    onIntent(const WorksStarted());
  }

  final GetWorks _getWorks;
  final StepWorkSelection _step;
  final bool loadAll;
  int _requestVersion = 0;

  Future<List<WorkItem>> _fetchDefault() => _getWorks.fetch(
        limit: loadAll ? null : 10,
        persistCache: !loadAll,
      );

  Future<List<WorkItem>> _fetchType(String? type) => _getWorks.fetch(
        limit: loadAll ? null : 10,
        persistCache: true,
        type: type,
      );

  Future<void> _loadInitial() async {
    final version = ++_requestVersion;
    final List<WorkItem> fallback =
        loadAll ? const [] : _getWorks().take(10).toList();
    emit(state.copyWith(
      works: fallback,
      status: WorksStatus.loading,
      clearSelection: true,
      clearError: true,
    ));
    if (!loadAll) await _restoreCache(version, null);
    if (!_isCurrent(version)) return;
    try {
      final live = loadAll
          ? await _fetchDefault()
          : await HomeRequestSequence.works(_fetchDefault);
      if (_isCurrent(version)) _emitLoaded(live);
    } catch (_) {
      _emitError(version);
    }
  }

  Future<void> _loadSelectedType() async {
    final version = ++_requestVersion;
    final type = state.selectedType.apiValue;
    emit(state.copyWith(
      status: WorksStatus.loading,
      clearSelection: true,
      clearError: true,
    ));
    await _restoreCache(version, type);
    if (!_isCurrent(version)) return;
    try {
      final live = await _fetchType(type);
      if (_isCurrent(version)) _emitLoaded(live);
    } catch (_) {
      _emitError(version);
    }
  }

  Future<void> _restoreCache(int version, String? type) async {
    try {
      final cached = await _getWorks.cached(type: type);
      if (!_isCurrent(version) || cached == null) return;
      emit(state.copyWith(
        works: _limit(cached),
        status: WorksStatus.loading,
        clearSelection: true,
        clearError: true,
      ));
    } catch (_) {}
  }

  List<WorkItem> _limit(List<WorkItem> works) =>
      loadAll ? works : works.take(10).toList();

  void _emitLoaded(List<WorkItem> works) {
    emit(state.copyWith(
      works: works,
      status: WorksStatus.loaded,
      clearSelection: true,
      clearError: true,
    ));
  }

  void _emitError(int version) {
    if (!_isCurrent(version)) return;
    emit(state.copyWith(
      status: WorksStatus.error,
      error: 'مش قادرين نحمل الأعمال دلوقتي. حاول تاني.',
    ));
  }

  bool _isCurrent(int version) => !isClosed && version == _requestVersion;

  void _selectType(WorksInstallationType type) {
    if (type == state.selectedType) {
      if (state.status == WorksStatus.error) _loadSelectedType();
      return;
    }
    emit(state.copyWith(
      selectedType: type,
      clearSelection: true,
      status: WorksStatus.loading,
      clearError: true,
    ));
    _loadSelectedType();
  }

  @override
  void onIntent(WorksIntent intent) {
    switch (intent) {
      case WorksStarted():
        _loadInitial();
      case WorkInstallationTypeSelected(:final type):
        _selectType(type);
      case WorksRetryRequested():
        _loadSelectedType();
      case WorkOpened(:final number):
        final index = state.works.indexWhere((work) => work.number == number);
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
