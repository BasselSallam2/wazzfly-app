import 'package:flutter/material.dart';

/// Wazzfly professional blue & white color tokens.
class AppColors {
  AppColors._();

  // ── Brand
  static const Color brandBlue = Color(0xFF1565C0);
  static const Color slateGrey = Color(0xFF64748B);
  static const Color espresso = Color(0xFF231500);
  static const Color ghostWhite = Color(0xFFFFFFFF);

  // ── Surfaces
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F9FF);
  static const Color surfaceContainer = Color(0xFFECEEF0);
  static const Color surfaceContainerHigh = Color(0xFFE6E8EA);
  static const Color surfaceContainerHighest = Color(0xFFE0E3E5);
  static const Color surfaceVariant = Color(0xFFE0E3E5);
  static const Color surfaceDim = Color(0xFFD8DADC);
  static const Color background = Color(0xFFFFFFFF);

  // ── Foregrounds
  static const Color onSurface = Color(0xFF1A237E);
  static const Color onSurfaceVariant = Color(0xFF455A64);
  static const Color onBackground = Color(0xFF1A237E);
  static const Color outline = Color(0xFF76777D);
  static const Color outlineVariant = Color(0xFFC6C6CD);

  // ── Primary (Brand Blue)
  static const Color primary = brandBlue;
  static const Color primaryContainer = Color(0xFFE3F2FD);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF0D47A1);

  // ── Secondary
  static const Color secondary = Color(0xFF0277BD);
  static const Color secondaryContainer = Color(0xFFB3E5FC);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF01579B);

  // ── Tertiary (Espresso)
  static const Color tertiary = espresso;
  static const Color tertiaryContainer = Color(0xFF271901);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onTertiaryContainer = Color(0xFF98805D);

  // ── Semantic
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  static const Color success = Color(0xFF138A36);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFD7F2DF);

  static const Color warning = Color(0xFFA66200);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE3BF);

  static const Color info = Color(0xFF1565C0);
  static const Color onInfo = Color(0xFFFFFFFF);
  static const Color infoContainer = Color(0xFFE3F2FD);

  // ── Status helpers (project / milestone)
  static Color statusOpen() => info;
  static Color statusInProgress() => info;
  static Color statusCompleted() => success;
  static Color statusCancelled() => slateGrey;
  static Color statusRejected() => error;
  static Color statusPending() => warning;
  static Color statusDelivered() => warning;
  static Color statusApproved() => success;
}
