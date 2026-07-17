import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/components/app_button.dart';
import '../../../core/theme/components/app_states.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class AdminBlockedScreen extends ConsumerWidget {
  const AdminBlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppEmptyState(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Admins use the web dashboard',
              body:
                  'Administrative tools are not available in the mobile app. Please open the Wazzfly admin dashboard from a desktop browser.',
            ),
            const Gap(AppSpacing.lg),
            AppButton.secondary(
              label: 'Sign out',
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}
