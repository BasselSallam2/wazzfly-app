import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../../../shared/models/user.dart';

class PublicProfileHeader extends StatelessWidget {
  const PublicProfileHeader({super.key, required this.user});
  final UserDto user;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = userImageUrlFromValue(user.image);
    return AppCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.surfaceContainerHigh,
            backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                ? NetworkImage(avatarUrl!)
                : null,
            child: (avatarUrl?.isEmpty ?? true)
                ? const Icon(
                    Icons.person,
                    size: 36,
                    color: AppColors.onSurfaceVariant,
                  )
                : null,
          ),
          const Gap(AppSpacing.sm),
          Text(user.name, style: AppTypography.h2),
          Text(
            user.type,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (user.bio?.isNotEmpty ?? false) ...[
            const Gap(AppSpacing.md),
            Text(user.bio!, textAlign: TextAlign.center),
          ],
          if (user.isFreelancer) ...[
            const Gap(AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                PublicProfileBadge(
                  label: 'Rating',
                  value: '${(user.rating ?? 0).toStringAsFixed(1)} ★',
                ),
                PublicProfileBadge(
                  label: 'Reviews',
                  value: '${user.ratingCount ?? 0}',
                ),
                PublicProfileBadge(
                  label: 'Done',
                  value: '${user.completedProjects ?? 0}',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class PublicProfileBadge extends StatelessWidget {
  const PublicProfileBadge({
    super.key,
    required this.label,
    required this.value,
  });
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h3.copyWith(color: AppColors.primary),
        ),
        Text(
          label,
          style: AppTypography.labelSm
              .copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
