import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';

import '../../domain/repositories/marble_catalog_repository.dart';
import 'marble_catalog_state.dart';

class MarbleCatalogCubit extends Cubit<MarbleCatalogState> {
  MarbleCatalogCubit(this.repository) : super(const MarbleCatalogState());

  final MarbleCatalogRepository repository;
  Timer? _debounce;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final result = await HomeRequestSequence.marble(
        () => repository.fetch(origin: state.origin.name, query: state.query),
      );
      emit(state.copyWith(
        items: result.items.take(10).toList(),
        updatedAt: result.updatedAt,
        loading: false,
        offline: false,
      ));
    } catch (_) {
      final cache = await repository.cached();
      if (cache != null) {
        emit(state.copyWith(
          items: cache.items.take(10).toList(),
          updatedAt: cache.updatedAt,
          loading: false,
          offline: true,
        ));
      } else {
        emit(state.copyWith(
          loading: false,
          error: 'مش قادرين نحمل الكتالوج دلوقتي. حاول تاني.',
        ));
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
    return super.close();
  }
}
