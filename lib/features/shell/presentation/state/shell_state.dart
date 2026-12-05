// Page chrome state: has the page scrolled, is the phone menu open.
import 'package:equatable/equatable.dart';

class ShellState extends Equatable {
  const ShellState({this.isScrolled = false, this.isMenuOpen = false});

  final bool isScrolled;
  final bool isMenuOpen;

  ShellState copyWith({bool? isScrolled, bool? isMenuOpen}) => ShellState(
        isScrolled: isScrolled ?? this.isScrolled,
        isMenuOpen: isMenuOpen ?? this.isMenuOpen,
      );

  @override
  List<Object?> get props => [isScrolled, isMenuOpen];
}
