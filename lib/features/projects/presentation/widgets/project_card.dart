import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_status_chip.dart';
import '../../data/dtos/project_dto.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});
  final ProjectDto project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project.title,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(AppSpacing.sm),
              AppStatusChip(project.status, dense: true, isProject: true),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(
            project.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const Gap(AppSpacing.md),
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const Gap(AppSpacing.xs),
              AppMoneyText(
                project.budget,
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.onSurface),
              ),
              const Spacer(),
              const Icon(
                Icons.flag_outlined,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const Gap(AppSpacing.xs),
              Text(
                '${project.milestones.length} milestones',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
