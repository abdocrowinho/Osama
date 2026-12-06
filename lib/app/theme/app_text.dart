import 'package:flutter/painting.dart';

/// Two voices: Amiri for titles (calligraphic serif), Plex Arabic for text.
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
        fontFamily: 'Plex',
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
        fontFamily: 'Plex',
        fontSize: 13,
        height: 1.4,
        letterSpacing: 0,
        color: color,
        fontWeight: FontWeight.w500,
      );
}
