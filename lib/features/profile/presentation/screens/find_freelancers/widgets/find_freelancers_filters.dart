import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class FindFreelancersFilters extends StatelessWidget {
  const FindFreelancersFilters({
    super.key,
    required this.nameController,
    required this.skillController,
    required this.onChanged,
  });

  final TextEditingController nameController;
  final TextEditingController skillController;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: AppTextField(
            label: 'Name',
            controller: nameController,
            hint: 'Search by name or email',
            prefix: const Icon(Icons.person_search),
            onChanged: (_) => onChanged(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: AppTextField(
            label: 'Skills',
            controller: skillController,
            hint: 'e.g. Flutter, design',
            prefix: const Icon(Icons.psychology_outlined),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}
