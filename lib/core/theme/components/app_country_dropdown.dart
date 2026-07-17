import 'package:flutter/material.dart';

import '../../constants/country_codes.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// Country picker for registration — sends ISO 3166-1 alpha-2 `code`.
class AppCountryDropdown extends StatelessWidget {
  const AppCountryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.validator,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Country',
          style: AppTypography.labelMd.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        const Gap(AppSpacing.sm),
        DropdownButtonFormField<String>(
          key: ValueKey<String>(value),
          isExpanded: true,
          initialValue: value,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.public_outlined),
          ),
          items: kSignupCountries
              .map(
                (c) => DropdownMenuItem(
                  value: c.code,
                  child: Text(
                    '${c.name} (${c.code})',
                    style: AppTypography.bodyMd,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) {
              onChanged(v);
            }
          },
          validator:
              validator ?? (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }
}
