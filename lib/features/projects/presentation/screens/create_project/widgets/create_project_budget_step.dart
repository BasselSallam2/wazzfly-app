import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_text_field.dart';
import 'create_project_milestone_editor.dart';

class CreateProjectBudgetStep extends StatelessWidget {
  const CreateProjectBudgetStep({
    super.key,
    required this.projectType,
    required this.onProjectTypeChanged,
    required this.budgetController,
    required this.depositController,
    required this.deadline,
    required this.onDeadlinePicked,
  });

  final String projectType;
  final ValueChanged<String> onProjectTypeChanged;
  final TextEditingController budgetController;
  final TextEditingController depositController;
  final DateTime? deadline;
  final ValueChanged<DateTime> onDeadlinePicked;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Project type', style: AppTypography.labelMd),
          const Gap(AppSpacing.sm),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'fixed', label: Text('Fixed')),
              ButtonSegment(value: 'hourly', label: Text('Hourly')),
            ],
            selected: {projectType},
            onSelectionChanged: (s) => onProjectTypeChanged(s.first),
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Budget (KWD)',
            controller: budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Deposit (KWD)',
            controller: depositController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
            helperText: 'Held in escrow when freelancer accepts.',
          ),
          const Gap(AppSpacing.md),
          DateField(
            label: 'Project deadline',
            value: deadline,
            onPicked: onDeadlinePicked,
          ),
        ],
      );
}
