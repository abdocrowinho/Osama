// Navigation logic: bar style after scrolling, menu, jump to a section.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/shell/presentation/event/shell_event.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';

class ShellCubit extends MviCubit<ShellIntent, ShellState, ShellEvent> {
  ShellCubit() : super(const ShellState());

  static const _scrolledThreshold = 80.0;

  @override
  void onIntent(ShellIntent intent) {
    switch (intent) {
      case ScrollOffsetChanged(:final offset):
        final scrolled = offset > _scrolledThreshold;
        if (scrolled != state.isScrolled) {
          emit(state.copyWith(isScrolled: scrolled));
        }
      case SectionRequested(:final section):
        emit(state.copyWith(isMenuOpen: false));
        sendEvent(ScrollToSection(section));
      case MenuToggled():
        emit(state.copyWith(isMenuOpen: !state.isMenuOpen));
    }
  }
}
