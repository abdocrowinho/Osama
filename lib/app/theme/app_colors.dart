import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const backgroundLight = Color(0xFFF7F3EC);
  static const backgroundDark = Color(0xFF0F0C09);
  static const alternateLight = Color(0xFFFFFFFF);
  static const alternateDark = Color(0xFF1A130C);
  static const textLight = Color(0xFFF7EFE3);
  static const textDark = Color(0xFF1A120A);
  static const brandColor = accentLight;
  static const mutedLight = Color(0xFF6B5F52);
  static const mutedDark = Color(0xFFB9AC9A);
  static const accentLight = Color(0xFF8C5A2B);
  static const accentDark = Color(0xFFE0B17A);
  static const dividerLight = Color(0x12000000);
  static const dividerDark = Color(0x21FFFFFF);

  // Compatibility aliases for existing widgets while the palette is migrated.
  static const surfaceLight = alternateLight;
  static const surfaceDark = alternateDark;
  static const panelLight = alternateLight;
  static const panelDark = alternateDark;
  static const textSecondaryLight = mutedLight;
  static const textSecondaryDark = mutedDark;
  static const softLight = mutedLight;
  static const softDark = mutedDark;
  static const brassLight = accentLight;
  static const brassDark = accentDark;
  static const hairlineLight = dividerLight;
  static const hairlineDark = dividerDark;
  static const logoRedDark = accentDark;
  static const logoRedLight = accentLight;
}
