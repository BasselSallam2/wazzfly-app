import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';

class PublicProfileSkills extends StatelessWidget {
  const PublicProfileSkills({super.key, required this.skills});
  final List<String> skills;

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
            for (final s in skills) Chip(label: Text(s)),
          ],
        ),
      ],
    );
  }
}
