import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_money_text.dart';
import '../../../../../../shared/models/user.dart';
import 'profile_stat_row.dart';

class ProfileStatsCard extends StatelessWidget {
  const ProfileStatsCard({super.key, required this.user});
  final UserDto user;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          ProfileStatRow(
            label: user.isClient ? 'Wallet' : 'Earnings wallet',
            value: AppMoneyText(
              user.balance ?? 0,
              style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (user.isClient) ...[
            const Divider(),
            ProfileStatRow(
              label: 'Connects',
              value: Text(
                '${user.connects?.length ?? 0}',
                style: AppTypography.bodyMd
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
          if (user.isFreelancer) ...[
            const Divider(),
            ProfileStatRow(
              label: 'Completed projects',
              value: Text(
                '${user.completedProjects ?? 0}',
                style: AppTypography.bodyMd
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(),
            ProfileStatRow(
              label: 'Rating',
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star,
                    color: AppColors.warning,
                    size: 18,
                  ),
                  const Gap(AppSpacing.xs),
                  Text(
                    '${(user.rating ?? 0).toStringAsFixed(1)} (${user.ratingCount ?? 0})',
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
