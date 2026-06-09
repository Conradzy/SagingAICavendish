import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  static TextStyle poppins({
    double? size,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  static TextStyle mono({
    double? size,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.gray600,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle display(double size, {Color color = AppColors.ink}) =>
      poppins(size: size, weight: FontWeight.w800, color: color, letterSpacing: -0.03, height: 1.05);

  static TextStyle title(double size, {Color color = AppColors.ink}) =>
      poppins(size: size, weight: FontWeight.w700, color: color, letterSpacing: -0.02, height: 1.15);

  static TextStyle section(double size, {Color color = AppColors.ink}) =>
      poppins(size: size, weight: FontWeight.w700, color: color, letterSpacing: -0.01);

  static TextStyle body(
    double size, {
    Color color = AppColors.gray600,
    FontWeight weight = FontWeight.w400,
    double? height,
    FontStyle? fontStyle,
  }) =>
      poppins(size: size, weight: weight, color: color, height: height ?? 1.5, fontStyle: fontStyle);
}
