import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
              title: const Text('English'),
              onTap: () => Navigator.of(ctx).pop('en'),
            ),
            ListTile(
              leading: const Text('🇸🇦', style: TextStyle(fontSize: 22)),
              title: const Text('العربية'),
              onTap: () => Navigator.of(ctx).pop('ar'),
            ),
          ],
        ),
      ),
    );
    if (selected != null && context.mounted) {
      await context.setLocale(Locale(selected));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final localeCode = context.locale.languageCode;
    final avatarUrl = me != null ? userImageUrlFromValue(me.image) : null;

    return AppScaffold(
      appBar: const AppAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (me != null)
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                        ? NetworkImage(avatarUrl!)
                        : null,
                    child: (avatarUrl?.isEmpty ?? true)
                        ? const Icon(
                            Icons.person,
                            color: AppColors.onSurfaceVariant,
                          )
                        : null,
                  ),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          me.name,
                          style: AppTypography.bodyMd
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          me.email,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const Gap(AppSpacing.lg),
          const _SectionHeader(title: 'Account'),
          _Tile(
            icon: Icons.lock_outline,
            label: 'Change password',
            onTap: () => context.push('/settings/change-password'),
          ),
          _Tile(
            icon: Icons.support_agent_outlined,
            label: 'Support tickets',
            onTap: () => context.push('/tickets'),
          ),
          const Gap(AppSpacing.lg),
          const _SectionHeader(title: 'Preferences'),
          _Tile(
            icon: Icons.language_outlined,
            label: 'Language',
            trailing: Text(
              localeCode == 'ar' ? 'العربية' : 'English',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            onTap: () => _pickLanguage(context),
          ),
          const Gap(AppSpacing.lg),
          const _SectionHeader(title: 'About'),
          _Tile(
            icon: Icons.info_outline,
            label: 'App info',
            trailing: Text(
              'v0.1.0',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const Gap(AppSpacing.xl),
          AppCard(
            onTap: () => _confirmLogout(context, ref),
            child: Row(
              children: [
                const Icon(Icons.logout, color: AppColors.error),
                const Gap(AppSpacing.md),
                Text(
                  'Log out',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.labelSm
            .copyWith(color: AppColors.onSurfaceVariant),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: AppColors.onSurfaceVariant),
            const Gap(AppSpacing.md),
            Expanded(child: Text(label, style: AppTypography.bodyMd)),
            if (trailing != null) trailing!,
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                color: AppColors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
