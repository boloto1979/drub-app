import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_theme.dart';

abstract final class AppText {
  static TextStyle title({
    double size = 30,
    Color color = AppColors.lightTextPrimary,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.cormorantGaramond(
        color: color,
        fontSize: size,
        fontWeight: weight,
        height: 1.16,
      );

  static TextStyle figure({required double size, required Color color}) =>
      GoogleFonts.poppins(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w300,
        letterSpacing: size * -0.03,
        height: 1.3,
      );

  static TextStyle body({Color color = AppColors.lightTextSecondary}) =>
      GoogleFonts.poppins(color: color, fontSize: 14, height: 1.64);

  static TextStyle button({
    required Color color,
    FontWeight weight = FontWeight.w600,
  }) =>
      GoogleFonts.poppins(
        color: color,
        fontSize: 14,
        fontWeight: weight,
        height: 1.43,
      );

  static TextStyle row({
    Color color = AppColors.lightTextPrimary,
    FontWeight weight = FontWeight.w500,
  }) =>
      GoogleFonts.poppins(
        color: color,
        fontSize: 15,
        fontWeight: weight,
        height: 1.47,
      );

  static TextStyle caption({FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.poppins(
        color: AppColors.lightTextSecondary,
        fontSize: 13,
        fontWeight: weight,
        height: 1.54,
      );

  static TextStyle label({Color color = AppColors.lightTextSecondary}) =>
      GoogleFonts.poppins(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
        height: 1.5,
      );

  static TextStyle action({Color? color}) => GoogleFonts.poppins(
        color: color,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      );
}
