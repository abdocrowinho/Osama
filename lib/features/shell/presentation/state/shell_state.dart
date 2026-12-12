// Page chrome state: scroll, phone menu, and the chosen theme.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/core/model/site_section.dart';

class ShellState extends Equatable {
  const ShellState({
    this.isScrolled = false,
    this.isMenuOpen = false,
    this.isDarkTheme = false,
    this.activeSection = SiteSection.home,
    this.standaloneSection,
  });

  final bool isScrolled;
  final bool isMenuOpen;
  final bool isDarkTheme;
  final SiteSection activeSection;
  final SiteSection? standaloneSection;

  ShellState copyWith({bool? isScrolled, bool? isMenuOpen, bool? isDarkTheme, SiteSection? activeSection, SiteSection? standaloneSection, bool clearStandaloneSection = false}) =>
      ShellState(
        isScrolled: isScrolled ?? this.isScrolled,
        isMenuOpen: isMenuOpen ?? this.isMenuOpen,
        isDarkTheme: isDarkTheme ?? this.isDarkTheme,
        activeSection: activeSection ?? this.activeSection,
        standaloneSection: clearStandaloneSection ? null : standaloneSection ?? this.standaloneSection,
      );

  @override
  List<Object?> get props => [isScrolled, isMenuOpen, isDarkTheme, activeSection, standaloneSection];
}
