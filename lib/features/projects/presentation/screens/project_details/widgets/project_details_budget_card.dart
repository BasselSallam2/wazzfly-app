import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_money_text.dart';
import '../../../../data/dtos/project_dto.dart';
import 'project_details_helpers.dart';

class ProjectDetailsBudgetCard extends StatelessWidget {
  const ProjectDetailsBudgetCard({super.key, required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: ProjectBudgetStat(
              label: 'Budget',
              value: AppMoneyText(project.budget, style: AppTypography.h3),
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.outlineVariant,
          ),
          Expanded(
            child: ProjectBudgetStat(
              label: 'Deposit',
              value: AppMoneyText(project.deposite, style: AppTypography.h3),
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.outlineVariant,
          ),
          Expanded(
            child: ProjectBudgetStat(
              label: 'Deadline',
              value: Text(
                fmtDate(project.deadline),
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectBudgetStat extends StatelessWidget {
  const ProjectBudgetStat({super.key, required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const Gap(AppSpacing.xs),
        value,
      ],
    );
  }
}
