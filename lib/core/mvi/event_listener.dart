import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:osama_marble/core/mvi/mvi_cubit.dart';

/// Listens to the one-shot event stream of an [MviCubit].
class EventListener<E> extends StatefulWidget {
  const EventListener({
    super.key,
    required this.cubit,
    required this.onEvent,
    required this.child,
  });

  final MviCubit<dynamic, dynamic, E> cubit;
  final void Function(E event) onEvent;
  final Widget child;

  @override
  State<EventListener<E>> createState() => _EventListenerState<E>();
}

class _EventListenerState<E> extends State<EventListener<E>> {
  StreamSubscription<E>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.cubit.events.listen((e) => widget.onEvent(e));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
