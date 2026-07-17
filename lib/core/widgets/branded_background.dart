import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_logo.dart';

/// Subtle logo watermark for blank screen backgrounds.
class BrandedBackground extends StatelessWidget {
  const BrandedBackground({
    super.key,
    required this.child,
    this.showWatermark = true,
  });

  final Widget child;
  final bool showWatermark;

  @override
  Widget build(BuildContext context) {
    if (!showWatermark) return child;

    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final markSize = shortestSide * 0.4;

    return Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: AppLogo(
            variant: AppLogoVariant.mark,
            size: markSize,
            color: AppColors.primary.withValues(alpha: 0.06),
          ),
        ),
        child,
      ],
    );
  }
}
