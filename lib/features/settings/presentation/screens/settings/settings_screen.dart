import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/util/remote_media_url.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import 'widgets/settings_section_header.dart';
import 'widgets/settings_tile.dart';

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
          const SettingsSectionHeader(title: 'Account'),
          SettingsTile(
            icon: Icons.lock_outline,
            label: 'Change password',
            onTap: () => context.push('/settings/change-password'),
          ),
          SettingsTile(
            icon: Icons.support_agent_outlined,
            label: 'Support tickets',
            onTap: () => context.push('/tickets'),
          ),
          const Gap(AppSpacing.lg),
          const SettingsSectionHeader(title: 'Preferences'),
          SettingsTile(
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
          const SettingsSectionHeader(title: 'About'),
          SettingsTile(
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
