import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../../../core/theme/components/app_money_text.dart';
import 'create_project_milestone_editor.dart';

class CreateProjectMilestonesStep extends StatelessWidget {
  const CreateProjectMilestonesStep({
    super.key,
    required this.milestones,
    required this.projectDeadline,
    required this.totalMilestones,
    required this.onRemoveAt,
    required this.onAdd,
    required this.onChanged,
  });

  final List<MilestoneDraft> milestones;
  final DateTime? projectDeadline;
  final num totalMilestones;
  final void Function(int index) onRemoveAt;
  final VoidCallback onAdd;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < milestones.length; i++) ...[
            MilestoneEditor(
              draft: milestones[i],
              index: i,
              projectDeadline: projectDeadline,
              onRemove: milestones.length > 1 ? () => onRemoveAt(i) : null,
              onChanged: onChanged,
            ),
            const Gap(AppSpacing.md),
          ],
          AppButton.secondary(
            label: 'Add milestone',
            icon: const Icon(Icons.add, size: 18),
            onPressed: onAdd,
          ),
          const Gap(AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total of milestones', style: AppTypography.labelMd),
              AppMoneyText(
                totalMilestones,
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      );
}
