import 'package:flutter/painting.dart';

abstract final class AppColors {
  static const backgroundLight = Color(0xFFFFFFFF);
  static const backgroundDark = Color(0xFF101010);
  static const alternateLight = Color(0xFFF6F6F4);
  static const alternateDark = Color(0xFF161616);
  static const textLight = Color(0xFFF2F2F2);
  static const textDark = Color(0xFF171717);
  static const brandColor = accentLight;
  static const mutedLight = Color(0xFF666666);
  static const mutedDark = Color(0xFFA5A5A5);
  static const accentLight = Color(0xFF8C5A2B);
  static const accentDark = Color(0xFF86BFAE);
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
