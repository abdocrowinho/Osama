import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/intro/presentation/intent/intro_intent.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

class IntroCubit extends MviCubit<IntroIntent, IntroState, Never> {
  IntroCubit() : super(const IntroState());

  @override
  void onIntent(IntroIntent intent) {
    switch (intent) {
      case IntroForceReleased():
        emit(const IntroState(index: 7, from: 7, target: 7, phase: IntroPhase.released));
      case IntroNext():
        if (state.phase != IntroPhase.idle) return;
        if (state.index == 7) {
          emit(IntroState(index: 7, from: 7, target: 8, phase: IntroPhase.animating));
        } else {
          emit(IntroState(index: state.index, from: state.index, target: state.index + 1, phase: IntroPhase.animating));
        }
      case IntroPrevious():
        if (state.phase != IntroPhase.idle || state.index == 0) return;
        emit(IntroState(index: state.index, from: state.index, target: state.index - 1, phase: IntroPhase.animating));
      case IntroAnimationFinished():
        if (!state.busy || state.target > 7 || state.target < 0) return;
        emit(IntroState(index: state.target, from: state.target, target: state.target));
      case IntroReleaseFinished():
        if (state.busy && state.target == 8) emit(const IntroState(index: 7, from: 7, target: 7, phase: IntroPhase.released));
      case IntroReenter(:final offset):
        if (state.phase != IntroPhase.released || offset > 2) return;
        emit(const IntroState(index: 7, from: 7, target: 7, phase: IntroPhase.animating, reentering: true));
      case IntroReenterHome():
        emit(const IntroState(index: 0, from: 0, target: 0));
    }
  }
}
