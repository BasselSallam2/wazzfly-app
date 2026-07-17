import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class EditProfileBasicFields extends StatelessWidget {
  const EditProfileBasicFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.bioController,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController bioController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(label: 'Full name', controller: nameController),
        const Gap(AppSpacing.md),
        AppTextField(
          label: 'Phone',
          controller: phoneController,
          keyboardType: TextInputType.phone,
        ),
        const Gap(AppSpacing.md),
        AppTextField(
          label: 'Bio',
          controller: bioController,
          maxLines: 4,
          minLines: 2,
        ),
      ],
    );
  }
}
