import 'package:flutter/painting.dart';

/// Two voices: Amiri for titles (calligraphic serif), Reem Kufi for UI text.
abstract final class AppText {
  static TextStyle display(double size, {Color? color}) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        height: 1.22,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle body(double size,
          {Color? color, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: 'ReemKufi',
        fontSize: size,
        height: 1.68,
        color: color,
        fontWeight: weight,
      );

  static TextStyle hand(double size, {Color? color}) =>
      TextStyle(
        fontFamily: 'Ruqaa',
        fontSize: size,
        height: 1.9,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle label({Color? color}) => TextStyle(
        fontFamily: 'ReemKufi',
        fontSize: 13,
        height: 1.4,
        letterSpacing: 0,
        color: color,
        fontWeight: FontWeight.w500,
      );
}
