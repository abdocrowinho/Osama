import 'package:flutter/painting.dart';

abstract final class AppText {
  static TextStyle display(double size, {Color? color}) => TextStyle(
        fontFamily: 'ReemKufi',
        fontSize: size,
        height: 1.45,
        color: color,
        fontWeight: FontWeight.w700,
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

  static TextStyle hand(double size, {Color? color}) => TextStyle(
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
