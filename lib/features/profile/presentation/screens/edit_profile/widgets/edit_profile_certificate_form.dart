import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

class EditProfileCertificateForm extends StatelessWidget {
  const EditProfileCertificateForm({
    super.key,
    required this.titleController,
    required this.issuerController,
    required this.issuedAt,
    required this.onIssuedAtChanged,
    required this.certKey,
    required this.certPreviewUrl,
    required this.onPickImage,
    required this.onAdd,
  });

  final TextEditingController titleController;
  final TextEditingController issuerController;
  final DateTime issuedAt;
  final ValueChanged<DateTime> onIssuedAtChanged;
  final String? certKey;
  final String? certPreviewUrl;
  final VoidCallback onPickImage;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('Certificates', style: AppTypography.h3),
          ],
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Title',
          controller: titleController,
          hint: 'e.g. Flutter Advanced',
        ),
        const Gap(AppSpacing.md),
        AppTextField(
          label: 'Issuer',
          controller: issuerController,
          hint: 'e.g. Google',
        ),
        const Gap(AppSpacing.md),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Issued on'),
          subtitle: Text(DateFormat.yMMMd().format(issuedAt)),
          trailing: const Icon(Icons.calendar_today_outlined),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: issuedAt,
              firstDate: DateTime(1970),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              onIssuedAtChanged(picked);
            }
          },
        ),
        const Gap(AppSpacing.xs),
        Row(
          children: [
            AppButton.secondary(
              label: certKey == null ? 'Upload image' : 'Change image',
              icon: const Icon(Icons.upload_outlined, size: 18),
              onPressed: onPickImage,
              expand: false,
            ),
            const Gap(AppSpacing.sm),
            if (certKey != null)
              Text(
                'Image uploaded',
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
          ],
        ),
        if (certPreviewUrl?.isNotEmpty ?? false) ...[
          const Gap(AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              certPreviewUrl!,
              width: 88,
              height: 88,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
        const Gap(AppSpacing.sm),
        AppButton.tertiary(
          label: 'Add certificate',
          icon: const Icon(Icons.add, size: 18),
          onPressed: onAdd,
        ),
      ],
    );
  }
}
