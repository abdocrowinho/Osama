import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Base of every screen logic class (the "ViewModel" of this project).
///
/// MVI on top of Cubit:
///  - [I] intents come in through [onIntent]
///  - [S] state goes out through the Cubit stream
///  - [E] one-shot events (open a link, show a message) go out through [events]
abstract class MviCubit<I, S, E> extends Cubit<S> {
  MviCubit(super.initialState);

  final StreamController<E> _events = StreamController<E>.broadcast();

  Stream<E> get events => _events.stream;

  void onIntent(I intent);

  @protected
  void sendEvent(E event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  Future<void> close() {
    _events.close();
    return super.close();
  }
}
