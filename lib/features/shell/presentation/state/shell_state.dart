// Page chrome state: scroll, phone menu, and the chosen theme.
import 'package:equatable/equatable.dart';

class ShellState extends Equatable {
  const ShellState({
    this.isScrolled = false,
    this.isMenuOpen = false,
    this.isDarkTheme = false,
  });

  final bool isScrolled;
  final bool isMenuOpen;
  final bool isDarkTheme;

  ShellState copyWith({bool? isScrolled, bool? isMenuOpen, bool? isDarkTheme}) =>
      ShellState(
        isScrolled: isScrolled ?? this.isScrolled,
        isMenuOpen: isMenuOpen ?? this.isMenuOpen,
        isDarkTheme: isDarkTheme ?? this.isDarkTheme,
      );

  @override
  List<Object?> get props => [isScrolled, isMenuOpen, isDarkTheme];
}
