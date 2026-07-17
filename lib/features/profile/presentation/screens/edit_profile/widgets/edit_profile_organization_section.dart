import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class EditProfileOrganizationSection extends StatelessWidget {
  const EditProfileOrganizationSection({
    super.key,
    required this.nameController,
    required this.addressController,
    required this.mailController,
  });

  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController mailController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Organization', style: AppTypography.h3),
        const Gap(AppSpacing.sm),
        AppTextField(label: 'Organization name', controller: nameController),
        const Gap(AppSpacing.md),
        AppTextField(label: 'Address', controller: addressController),
        const Gap(AppSpacing.md),
        AppTextField(
          label: 'Email',
          controller: mailController,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }
}
