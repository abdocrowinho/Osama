// Navigation logic: bar style after scrolling, menu, theme, section jumps.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/storage/theme_store.dart';
import 'package:osama_marble/features/shell/presentation/event/shell_event.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';

class ShellCubit extends MviCubit<ShellIntent, ShellState, ShellEvent> {
  ShellCubit(this._themeStore) : super(const ShellState());

  final ThemeStore _themeStore;

  static const _scrolledThreshold = 80.0;

  /// Applies the theme the visitor picked on an earlier visit.
  Future<void> restoreTheme() async {
    final stored = await _themeStore.readDark();
    if (stored != null) emit(state.copyWith(isDarkTheme: stored));
  }

  @override
  void onIntent(ShellIntent intent) {
    switch (intent) {
      case ScrollOffsetChanged(:final offset):
        final scrolled = offset > _scrolledThreshold;
        if (scrolled != state.isScrolled) {
          emit(state.copyWith(isScrolled: scrolled));
        }
      case SectionRequested(:final section):
        if (state.standaloneSection != null) {
          if (state.standaloneSection == section) return;
          emit(state.copyWith(isMenuOpen: false));
          sendEvent(ScrollToSection(section));
          return;
        }
        emit(state.copyWith(isMenuOpen: false));
        sendEvent(ScrollToSection(section));
      case ActiveSectionChanged(:final section):
        if (state.activeSection != section) {
          emit(state.copyWith(activeSection: section));
        }
      case StandaloneSectionChanged(:final section):
        if (section == null) {
          emit(state.copyWith(
            clearStandaloneSection: true,
            activeSection: SiteSection.home,
          ));
        } else {
          emit(state.copyWith(
            standaloneSection: section,
            activeSection: section,
          ));
        }
      case MenuToggled():
        emit(state.copyWith(isMenuOpen: !state.isMenuOpen));
      case ThemeToggled():
        final dark = !state.isDarkTheme;
        emit(state.copyWith(isDarkTheme: dark));
        _themeStore.writeDark(dark);
    }
  }
}
