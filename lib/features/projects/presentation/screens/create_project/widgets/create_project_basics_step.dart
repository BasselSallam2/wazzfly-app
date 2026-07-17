import 'package:flutter/material.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class CreateProjectBasicsStep extends StatelessWidget {
  const CreateProjectBasicsStep({
    super.key,
    required this.titleController,
    required this.descriptionController,
  });

  final TextEditingController titleController;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Project title',
            controller: titleController,
            textInputAction: TextInputAction.next,
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Description',
            controller: descriptionController,
            maxLines: 6,
            minLines: 3,
          ),
        ],
      );
}
