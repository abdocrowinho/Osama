import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);

  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeData _build(AppPalette palette) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.brass,
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: palette.brass,
      secondary: palette.brass,
      surface: palette.surface,
      onSurface: palette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }
}
