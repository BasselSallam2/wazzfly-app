import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Inter typography per Stitch "Elite Professionalism" tokens.
class AppTypography {
  AppTypography._();

  static TextStyle _base(double size, FontWeight w, double lh, double ls) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: w,
        height: lh,
        letterSpacing: ls,
        color: AppColors.onSurface,
      );

  static TextStyle get display => _base(48, FontWeight.w700, 1.10, -0.96);
  static TextStyle get h1 => _base(36, FontWeight.w700, 1.20, -0.72);
  static TextStyle get h2 => _base(30, FontWeight.w600, 1.30, -0.30);
  static TextStyle get h3 => _base(24, FontWeight.w600, 1.40, -0.24);
  static TextStyle get bodyLg => _base(18, FontWeight.w400, 1.60, 0);
  static TextStyle get bodyMd => _base(16, FontWeight.w400, 1.60, 0);
  static TextStyle get bodySm => _base(14, FontWeight.w400, 1.50, 0);
  static TextStyle get labelMd => _base(14, FontWeight.w600, 1.00, 0.28);
  static TextStyle get labelSm => _base(12, FontWeight.w600, 1.00, 0.48);

  static TextTheme textTheme() => TextTheme(
        displayLarge: display,
        displayMedium: h1,
        displaySmall: h2,
        headlineMedium: h2,
        headlineSmall: h3,
        titleLarge: h3,
        titleMedium: bodyLg.copyWith(fontWeight: FontWeight.w600),
        titleSmall: bodyMd.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: bodyLg,
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelLarge: labelMd,
        labelMedium: labelMd,
        labelSmall: labelSm,
      );
}
