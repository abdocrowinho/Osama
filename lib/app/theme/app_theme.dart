// Builds the light and the dark theme from one palette each.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);

  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeData _build(AppPalette palette) => ThemeData(
        useMaterial3: true,
        brightness: palette.isDark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: palette.background,
        canvasColor: palette.background,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        extensions: <ThemeExtension<dynamic>>[palette],
      );
}
