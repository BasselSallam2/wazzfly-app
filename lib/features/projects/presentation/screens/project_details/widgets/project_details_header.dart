import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_status_chip.dart';
import '../../../../data/dtos/project_dto.dart';

class ProjectDetailsHeader extends StatelessWidget {
  const ProjectDetailsHeader({super.key, required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(project.title, style: AppTypography.h2),
              ),
              const Gap(AppSpacing.sm),
              AppStatusChip(project.status, isProject: true),
            ],
          ),
          const Gap(AppSpacing.sm),
          Text(
            project.description,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (project.rejectReason?.isNotEmpty ?? false) ...[
            const Gap(AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Reason: ${project.rejectReason}',
                style: AppTypography.bodySm.copyWith(color: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
