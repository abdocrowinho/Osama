import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_colors.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.surface,
    required this.panel,
    required this.onPanel,
    required this.textPrimary,
    required this.textSecondary,
    required this.muted,
    required this.soft,
    required this.brass,
    required this.hairline,
    required this.hairlineOnPanel,
    required this.glassFill,
    required this.glassBorder,
    required this.glassHighlight,
  });

  final bool isDark;
  final Color background;
  final Color surface;
  final Color panel;
  final Color onPanel;
  final Color textPrimary;
  final Color textSecondary;
  final Color muted;
  final Color soft;
  final Color brass;
  final Color hairline;
  final Color hairlineOnPanel;
  final Color glassFill;
  final Color glassBorder;
  final Color glassHighlight;

  static const light = AppPalette(
    isDark: false,
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    panel: AppColors.panelLight,
    onPanel: AppColors.textDark,
    textPrimary: AppColors.textDark,
    textSecondary: AppColors.textSecondaryLight,
    muted: AppColors.mutedLight,
    soft: AppColors.softLight,
    brass: AppColors.brassLight,
    hairline: AppColors.hairlineLight,
    hairlineOnPanel: AppColors.dividerLight,
    glassFill: Color(0xF5FFFFFF),
    glassBorder: Color(0x1F17181A),
    glassHighlight: Color(0x66FFFFFF),
  );

  static const dark = AppPalette(
    isDark: true,
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    panel: AppColors.panelDark,
    onPanel: AppColors.textLight,
    textPrimary: AppColors.textLight,
    textSecondary: AppColors.textSecondaryDark,
    muted: AppColors.mutedDark,
    soft: AppColors.softDark,
    brass: AppColors.brassDark,
    hairline: AppColors.hairlineDark,
    hairlineOnPanel: Color(0x21FFFFFF),
    glassFill: Color(0xE6141414),
    glassBorder: Color(0x26FFFFFF),
    glassHighlight: Color(0x1AFFFFFF),
  );

  /// Surfaces drawn over photos and video stay dark in both themes.
  Color get heroBackground => AppColors.backgroundDark;
  Color get heroText => AppColors.textLight;

  @override
  AppPalette copyWith({
    bool? isDark,
    Color? background,
    Color? surface,
    Color? panel,
    Color? onPanel,
    Color? textPrimary,
    Color? textSecondary,
    Color? muted,
    Color? soft,
    Color? brass,
    Color? hairline,
    Color? hairlineOnPanel,
    Color? glassFill,
    Color? glassBorder,
    Color? glassHighlight,
  }) =>
      AppPalette(
        isDark: isDark ?? this.isDark,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        panel: panel ?? this.panel,
        onPanel: onPanel ?? this.onPanel,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        muted: muted ?? this.muted,
        soft: soft ?? this.soft,
        brass: brass ?? this.brass,
        hairline: hairline ?? this.hairline,
        hairlineOnPanel: hairlineOnPanel ?? this.hairlineOnPanel,
        glassFill: glassFill ?? this.glassFill,
        glassBorder: glassBorder ?? this.glassBorder,
        glassHighlight: glassHighlight ?? this.glassHighlight,
      );

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      onPanel: Color.lerp(onPanel, other.onPanel, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      brass: Color.lerp(brass, other.brass, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineOnPanel: Color.lerp(hairlineOnPanel, other.hairlineOnPanel, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassHighlight: Color.lerp(glassHighlight, other.glassHighlight, t)!,
    );
  }
}

extension PaletteScope on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
