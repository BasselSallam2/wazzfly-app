import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/notification_dto.dart';
import '../controllers/notifications_providers.dart';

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
              itemBuilder: (_, i) => _NotificationTile(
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

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.n, required this.role});
  final NotificationDto n;
  final String role;

  void _navigate(BuildContext context) {
    final ref = n.linkRef;
    final type = n.linkType?.toLowerCase();
    if (ref == null || ref.isEmpty || type == null) return;
    switch (type) {
      case 'project':
        context.push('/$role/projects/$ref');
        break;
      case 'chat':
        context.push('/chats/$ref');
        break;
      case 'ticket':
        context.push('/tickets/$ref');
        break;
      case 'transaction':
        context.push('/wallet/tx/$ref');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey('notif-${n.id}'),
      background: Container(color: AppColors.errorContainer),
      onDismissed: (_) =>
          ref.read(notificationsProvider.notifier).remove(n.id),
      child: AppCard(
        onTap: () {
          if (!n.read) {
            ref.read(notificationsProvider.notifier).markRead(n.id);
          }
          _navigate(context);
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6, right: 8),
              decoration: BoxDecoration(
                color: n.read ? Colors.transparent : AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n.title.isEmpty ? 'Notification' : n.title,
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (n.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    _fmt(n.createdAt),
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    if (iso.isEmpty) return '';
    try {
      return DateFormat.yMMMd().add_jm().format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return '';
    }
  }
}
