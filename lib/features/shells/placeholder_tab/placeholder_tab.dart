import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/components/app_button.dart';
import '../../../core/theme/components/app_states.dart';
import '../../../core/widgets/app_app_bar.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../notifications/presentation/controllers/notifications_providers.dart';

class PlaceholderTab extends ConsumerWidget {
  const PlaceholderTab({
    super.key,
    required this.title,
    required this.icon,
    required this.phase,
  });

  final String title;
  final IconData icon;
  final String phase; // 'phase 2' | 'phase 3'

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: AppAppBar(
        title: title,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: AppEmptyState(
        icon: icon,
        title: title,
        body: 'Coming in $phase.',
      ),
    );
  }
}

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key, required this.role});
  final String role; // client | freelancer

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;

    final unread = ref.watch(unreadCountProvider);

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Home',
        actions: [
          IconButton(
            tooltip: 'Notifications',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (unread > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppLogo(size: 32, variant: AppLogoVariant.mark),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        user?.name ?? '',
                        style: AppTypography.h2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.xl),
            if (role == 'client') ...[
              AppButton.primary(
                label: 'Find freelancers',
                icon: const Icon(Icons.groups_outlined),
                expand: true,
                onPressed: () => context.push('/client/freelancers'),
              ),
              const Gap(AppSpacing.lg),
            ],
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You are signed in as',
                    style: AppTypography.bodySm
                        .copyWith(color: Colors.white70),
                  ),
                  const Gap(AppSpacing.xs),
                  Text(
                    role,
                    style: AppTypography.h2.copyWith(color: Colors.white),
                  ),
                  const Gap(AppSpacing.md),
                  Text(
                    role == 'client'
                        ? 'Phase 2 will unlock projects, milestone escrow, and your wallet.'
                        : 'Phase 2 will unlock browsing projects, delivering milestones, and withdrawing earnings.',
                    style: AppTypography.bodySm
                        .copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.xl),
            AppButton.secondary(
              label: 'Sign out',
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
              expand: false,
            ),
            const Gap(AppSpacing.sm),
            TextButton(
              onPressed: () => context.push('/reset-password'),
              child: const Text('Change password'),
            ),
          ],
        ),
      ),
    );
  }
}
