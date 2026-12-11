import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';

import '../../domain/repositories/marble_catalog_repository.dart';
import 'marble_catalog_state.dart';

class MarbleCatalogCubit extends Cubit<MarbleCatalogState> {
  MarbleCatalogCubit(this.repository, {this.loadAll = false}) : super(const MarbleCatalogState());

  final bool loadAll;
  int _requestVersion = 0;

  final MarbleCatalogRepository repository;
  Timer? _debounce;

  Future<void> load() async {
    final requestVersion = ++_requestVersion;
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final request = () => repository.fetch(
            origin: state.origin.name,
            query: state.query,
            limit: loadAll ? null : 10,
            persistCache: !loadAll,
          );
      final result = loadAll ? await request() : await HomeRequestSequence.marble(request);
      if (isClosed || requestVersion != _requestVersion) return;
      emit(state.copyWith(
        items: loadAll ? result.items : result.items.take(10).toList(),
        updatedAt: result.updatedAt,
        loading: false,
        offline: false,
      ));
    } catch (_) {
      if (isClosed || requestVersion != _requestVersion) return;
      if (loadAll) {
        emit(state.copyWith(loading: false, error: 'مش قادرين نحمل الكتالوج دلوقتي. حاول تاني.'));
        return;
      }
      final cache = await repository.cached();
      if (isClosed || requestVersion != _requestVersion) return;
      if (cache != null) {
        emit(state.copyWith(items: cache.items.take(10).toList(), updatedAt: cache.updatedAt, loading: false, offline: true));
      } else {
        emit(state.copyWith(loading: false, error: 'مش قادرين نحمل الكتالوج دلوقتي. حاول تاني.'));
      }
    }
  }

  void setOrigin(MarbleOrigin origin) {
    emit(state.copyWith(origin: origin));
    load();
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestVersion++;
    emit(const MarbleCatalogState());
    repository.dispose();
    return super.close();
  }
}
