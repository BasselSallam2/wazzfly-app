import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../../shared/models/user.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import 'widgets/profile_completeness_banner.dart';
import 'widgets/profile_header.dart';
import 'widgets/profile_section_link.dart';
import 'widgets/profile_stats_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    if (user == null) return const AppLoader();

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Profile',
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          ProfileHeader(user: user),
          const Gap(AppSpacing.lg),
          if (_needsCompletion(user)) const ProfileCompletenessBanner(),
          const Gap(AppSpacing.md),
          ProfileStatsCard(user: user),
          const Gap(AppSpacing.lg),
          AppButton.primary(
            label: 'Edit profile',
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => context.push('/profile/edit'),
          ),
          const Gap(AppSpacing.sm),
          AppButton.secondary(
            label: 'View public profile',
            icon: const Icon(Icons.public, size: 18),
            onPressed: () => context.push('/profile/${user.id}'),
          ),
          const Gap(AppSpacing.lg),
          if (user.isFreelancer) ...[
            ProfileSectionLink(
              icon: Icons.psychology_outlined,
              title: 'Skills',
              count: (user.skills ?? const []).length,
              onTap: () => context.push('/profile/edit?tab=skills'),
            ),
            ProfileSectionLink(
              icon: Icons.workspace_premium_outlined,
              title: 'Certificates',
              count: (user.certificates ?? const []).length,
              onTap: () => context.push('/profile/edit?tab=certificates'),
            ),
          ],
          if (user.isClient && (user.isOrganization ?? false))
            ProfileSectionLink(
              icon: Icons.business_outlined,
              title: 'Organization details',
              onTap: () => context.push('/profile/edit?tab=organization'),
            ),
        ],
      ),
    );
  }

  bool _needsCompletion(UserDto u) {
    if (!u.isFreelancer) return false;
    return (u.skills?.isEmpty ?? true) ||
        (u.certificates?.isEmpty ?? true) ||
        (u.bio?.isEmpty ?? true);
  }
}
