import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';

class ProfileCompletenessBanner extends StatelessWidget {
  const ProfileCompletenessBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.warning),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Text(
              'Complete your profile to unlock more projects.',
              style: AppTypography.bodySm.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
