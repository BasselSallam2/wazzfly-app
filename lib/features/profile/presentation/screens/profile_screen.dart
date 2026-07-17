import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../shared/models/user.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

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
          _ProfileHeader(user: user),
          const Gap(AppSpacing.lg),
          if (_needsCompletion(user)) const _CompletenessBanner(),
          const Gap(AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                _StatRow(
                  label: user.isClient ? 'Wallet' : 'Earnings wallet',
                  value: AppMoneyText(
                    user.balance ?? 0,
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (user.isClient) ...[
                  const Divider(),
                  _StatRow(
                    label: 'Connects',
                    value: Text(
                      '${user.connects?.length ?? 0}',
                      style: AppTypography.bodyMd
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                if (user.isFreelancer) ...[
                  const Divider(),
                  _StatRow(
                    label: 'Completed projects',
                    value: Text(
                      '${user.completedProjects ?? 0}',
                      style: AppTypography.bodyMd
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const Divider(),
                  _StatRow(
                    label: 'Rating',
                    value: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.warning,
                          size: 18,
                        ),
                        const Gap(AppSpacing.xs),
                        Text(
                          '${(user.rating ?? 0).toStringAsFixed(1)} (${user.ratingCount ?? 0})',
                          style: AppTypography.bodyMd
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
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
            _SectionLink(
              icon: Icons.psychology_outlined,
              title: 'Skills',
              count: (user.skills ?? const []).length,
              onTap: () => context.push('/profile/edit?tab=skills'),
            ),
            _SectionLink(
              icon: Icons.workspace_premium_outlined,
              title: 'Certificates',
              count: (user.certificates ?? const []).length,
              onTap: () => context.push('/profile/edit?tab=certificates'),
            ),
          ],
          if (user.isClient && (user.isOrganization ?? false))
            _SectionLink(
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});
  final UserDto user;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = userImageUrlFromValue(user.image);
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.surfaceContainerHigh,
            backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                ? NetworkImage(avatarUrl!)
                : null,
            child: (avatarUrl?.isEmpty ?? true)
                ? const Icon(
                    Icons.person,
                    size: 32,
                    color: AppColors.onSurfaceVariant,
                  )
                : null,
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: AppTypography.h3),
                Text(
                  user.email,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const Gap(AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.type.toUpperCase(),
                    style: AppTypography.labelSm
                        .copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMd),
          value,
        ],
      ),
    );
  }
}

class _SectionLink extends StatelessWidget {
  const _SectionLink({
    required this.icon,
    required this.title,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count != null)
            Text(
              '$count',
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _CompletenessBanner extends StatelessWidget {
  const _CompletenessBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.warning),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Text(
              'Complete your profile to unlock more projects.',
              style: AppTypography.bodySm.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
