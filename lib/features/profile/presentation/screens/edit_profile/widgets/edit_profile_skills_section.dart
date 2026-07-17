import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class EditProfileSkillsSection extends StatelessWidget {
  const EditProfileSkillsSection({
    super.key,
    required this.skills,
    required this.newSkillController,
    required this.onAddSkill,
    required this.onRemoveSkill,
  });

  final List<String> skills;
  final TextEditingController newSkillController;
  final VoidCallback onAddSkill;
  final void Function(int index) onRemoveSkill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Skills', style: AppTypography.h3),
        const Gap(AppSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < skills.length; i++)
              Chip(
                label: Text(skills[i]),
                onDeleted: () => onRemoveSkill(i),
              ),
          ],
        ),
        const Gap(AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: newSkillController,
                hint: 'Add a skill',
                onSubmitted: (_) => onAddSkill(),
              ),
            ),
            const Gap(AppSpacing.sm),
            AppButton.secondary(
              label: 'Add',
              onPressed: onAddSkill,
              expand: false,
            ),
          ],
        ),
      ],
    );
  }
}
