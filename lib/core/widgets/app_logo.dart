import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppLogoVariant { full, mark }

/// SINGLE source of truth for the brand logo. Every screen MUST use this
/// widget — never `Image.asset('logo...')` directly. Swap the brand later by
/// dropping new files into `assets/branding/` (see Mobile-app/README.md).
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 32,
    this.variant = AppLogoVariant.full,
    this.color,
  });

  /// Logical height. The natural aspect ratio of the asset is preserved.
  final double size;
  final AppLogoVariant variant;

  /// When set, the logo is rendered as a flat tinted silhouette in this color
  /// (useful for monochrome contexts like the dark splash screen). When null,
  /// the logo is shown in its full original colors.
  final Color? color;

  static const String _fullPath = 'assets/branding/logo.png';
  static const String _markPath = 'assets/branding/logo_mark.png';

  @override
  Widget build(BuildContext context) {
    final asset = variant == AppLogoVariant.full ? _fullPath : _markPath;
    return Image.asset(
      asset,
      height: size,
      fit: BoxFit.contain,
      color: color,
      colorBlendMode: color == null ? null : BlendMode.srcIn,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Wazzfly',
      errorBuilder: (_, __, ___) => _placeholder(context),
    );
  }

  /// Text-mark fallback while branding assets are missing (e.g. in tests or
  /// before the asset bundle has been built).
  Widget _placeholder(BuildContext context) {
    final mark = variant == AppLogoVariant.mark;
    final fg = color ?? AppColors.primary;

    if (mark) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fg,
          borderRadius: BorderRadius.circular(size * 0.22),
        ),
        alignment: Alignment.center,
        child: Text(
          'W',
          style: AppTypography.h3.copyWith(
            color: AppColors.onPrimary,
            fontSize: size * 0.55,
            height: 1.0,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fg,
            borderRadius: BorderRadius.circular(size * 0.22),
          ),
          alignment: Alignment.center,
          child: Text(
            'W',
            style: AppTypography.h3.copyWith(
              color: AppColors.onPrimary,
              fontSize: size * 0.55,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Wazzfly',
          style: AppTypography.h2.copyWith(
            color: fg,
            fontSize: size * 0.78,
            height: 1.0,
          ),
        ),
      ],
    );
  }
}
