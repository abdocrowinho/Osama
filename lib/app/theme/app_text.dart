import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppText {
  static TextStyle display(double size, {Color? color}) =>
      GoogleFonts.alexandria(
        fontSize: size,
        height: 1.35,
        color: color,
        fontWeight: FontWeight.w700,
      );

  static TextStyle body(double size,
          {Color? color, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.alexandria(
        fontSize: size,
        height: 1.9,
        color: color,
        fontWeight: weight,
      );

  static TextStyle hand(double size, {Color? color}) =>
      GoogleFonts.alexandria(
        fontSize: size,
        height: 1.9,
        color: color,
        fontWeight: FontWeight.w400,
      );

  static TextStyle label({Color? color}) => GoogleFonts.alexandria(
        fontSize: 13,
        height: 1.4,
        color: color,
        fontWeight: FontWeight.w400,
      );
}
