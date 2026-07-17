import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import 'widgets/register_role_card.dart';

class RegisterRoleScreen extends StatelessWidget {
  const RegisterRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Create account'),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('I am a…', style: AppTypography.h2),
            const Gap(AppSpacing.sm),
            Text(
              'Choose how you want to use Wazzfly. You can switch later.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.xl),
            RegisterRoleCard(
              icon: Icons.business_center_outlined,
              title: 'Client/Company',
              body: 'Post projects and hire freelancers.',
              onTap: () => context.push('/register/client'),
            ),
            const Gap(AppSpacing.md),
            RegisterRoleCard(
              icon: Icons.person_pin_circle_outlined,
              title: 'Freelancer',
              body: 'Browse projects and earn money.',
              onTap: () => context.push('/register/freelancer'),
            ),
          ],
        ),
      ),
    );
  }
}
