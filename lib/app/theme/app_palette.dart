// The two palettes of the site: daylight stone and black galaxy marble.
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

  /// Warm ivory stone, charcoal panels, quiet brass.
  static const light = AppPalette(
    isDark: false,
    background: AppColors.ivory,
    surface: AppColors.paper,
    panel: AppColors.charcoal,
    onPanel: AppColors.ivory,
    textPrimary: AppColors.ink,
    textSecondary: Color(0xFF3A3733),
    muted: AppColors.stone,
    soft: AppColors.beige,
    brass: AppColors.brass,
    hairline: AppColors.hairline,
    hairlineOnPanel: AppColors.hairlineLight,
    glassFill: Color(0x8CFAF7F1),
    glassBorder: Color(0x33FFFFFF),
    glassHighlight: Color(0x99FFFFFF),
  );

  /// Black galaxy: near-black stone with gold in the veins.
  static const dark = AppPalette(
    isDark: true,
    background: Color(0xFF07070A),
    surface: Color(0xFF101014),
    panel: Color(0xFF050507),
    onPanel: Color(0xFFF0E9DC),
    textPrimary: Color(0xFFF2ECE1),
    textSecondary: Color(0xFFD5CEC1),
    muted: Color(0xFF9A948A),
    soft: Color(0xFFBDB2A0),
    brass: Color(0xFFC9A96B),
    hairline: Color(0x2EFFFFFF),
    hairlineOnPanel: Color(0x2EFFFFFF),
    glassFill: Color(0x14FFFFFF),
    glassBorder: Color(0x24FFFFFF),
    glassHighlight: Color(0x1AFFFFFF),
  );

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

/// Reads the palette from the theme, falling back to daylight stone.
extension PaletteScope on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
