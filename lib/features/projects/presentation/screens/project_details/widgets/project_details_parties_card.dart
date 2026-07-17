import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../data/dtos/project_dto.dart';

class ProjectDetailsPartiesCard extends StatelessWidget {
  const ProjectDetailsPartiesCard({super.key, required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          ProjectPartyTile(
            label: 'Client',
            name: project.clientName ?? '—',
            id: project.clientId,
            imageValue: project.clientAvatarValue,
          ),
          const Divider(height: AppSpacing.lg),
          ProjectPartyTile(
            label: 'Freelancer',
            name: project.freelancerName ?? 'Unassigned',
            id: project.freelancerId,
            imageValue: project.freelancerAvatarValue,
          ),
        ],
      ),
    );
  }
}

class ProjectPartyTile extends StatelessWidget {
  const ProjectPartyTile({
    super.key,
    required this.label,
    required this.name,
    this.id,
    this.imageValue,
  });
  final String label;
  final String name;
  final String? id;
  final String? imageValue;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = userImageUrlFromValue(imageValue);
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.surfaceContainerHigh,
          backgroundImage: (avatarUrl?.isNotEmpty ?? false)
              ? NetworkImage(avatarUrl!)
              : null,
          child: (avatarUrl == null || avatarUrl.isEmpty)
              ? const Icon(Icons.person, color: AppColors.onSurfaceVariant)
              : null,
        ),
        const Gap(AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Gap(2),
              Text(
                name,
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (id != null && id!.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () =>
                GoRouter.of(context).push('/profile/$id'),
          ),
      ],
    );
  }
}
