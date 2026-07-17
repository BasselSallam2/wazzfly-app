import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../../../shared/models/user.dart';

class FindFreelancersListItem extends StatelessWidget {
  const FindFreelancersListItem({
    super.key,
    required this.user,
    required this.isConnected,
    required this.onOpenProfile,
    required this.onOpenChat,
    required this.onAssign,
    required this.onToggleConnect,
  });

  final UserDto user;
  final bool isConnected;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenChat;
  final VoidCallback onAssign;
  final VoidCallback onToggleConnect;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = userImageUrlFromValue(user.image);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.surfaceContainerHigh,
                backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                    ? NetworkImage(avatarUrl!)
                    : null,
                child: (avatarUrl?.isEmpty ?? true)
                    ? const Icon(
                        Icons.person,
                        color: AppColors.onSurfaceVariant,
                      )
                    : null,
              ),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (user.bio?.isNotEmpty ?? false) ...[
                      const Gap(4),
                      Text(
                        user.bio!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if ((user.skills?.isNotEmpty ?? false)) ...[
                      const Gap(AppSpacing.xs),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final s in user.skills!.take(6))
                            Chip(
                              label: Text(
                                s,
                                style: AppTypography.labelSm,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton.tertiary(
                label: 'Profile',
                icon: const Icon(Icons.open_in_new, size: 16),
                onPressed: onOpenProfile,
              ),
              AppButton.tertiary(
                label: 'Chat',
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  size: 16,
                ),
                onPressed: onOpenChat,
              ),
              AppButton.tertiary(
                label: 'Assign',
                icon: const Icon(
                  Icons.person_add_alt_1,
                  size: 16,
                ),
                onPressed: onAssign,
              ),
              AppButton.tertiary(
                label: isConnected ? 'Unconnect' : 'Connect',
                icon: Icon(
                  isConnected ? Icons.link_off : Icons.link,
                  size: 16,
                ),
                onPressed: onToggleConnect,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
