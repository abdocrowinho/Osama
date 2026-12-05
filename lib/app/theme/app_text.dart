import 'package:flutter/painting.dart';

import 'package:osama_marble/app/theme/app_colors.dart';

/// Two voices: Amiri for titles (calligraphic serif), Plex Arabic for text.
abstract final class AppText {
  static TextStyle display(double size, {Color color = AppColors.charcoal}) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        height: 1.3,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle body(double size,
          {Color color = AppColors.ink, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: 'Plex',
        fontSize: size,
        height: 1.8,
        color: color,
        fontWeight: weight,
      );

  static TextStyle hand(double size, {Color color = AppColors.ink}) =>
      TextStyle(
        fontFamily: 'Ruqaa',
        fontSize: size,
        height: 2.0,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle label({Color color = AppColors.stone}) => TextStyle(
        fontFamily: 'Plex',
        fontSize: 13,
        height: 1.4,
        letterSpacing: 0,
        color: color,
        fontWeight: FontWeight.w500,
      );
}
