import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/notifications_providers.dart';
import 'widgets/notifications_tile.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    if (user == null) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Notifications'),
        body: AppLoader(),
      );
    }
    final async = ref.watch(notificationsProvider);
    final role = user.type;

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Notifications',
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () =>
              ref.read(notificationsProvider.notifier).refresh(),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const AppEmptyState(
              icon: Icons.notifications_none_outlined,
              title: 'You\'re all caught up',
              body: 'New activity will show up here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(notificationsProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
              itemBuilder: (_, i) => NotificationsTile(
                n: items[i],
                role: role,
              ),
            ),
          );
        },
      ),
    );
  }
}
