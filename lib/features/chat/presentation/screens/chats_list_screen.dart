import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/chat_dtos.dart';
import '../controllers/chats_providers.dart';
import '../controllers/chat_unread_providers.dart';

class ChatsListScreen extends ConsumerWidget {
  const ChatsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final async = ref.watch(chatsListProvider);

    return AppScaffold(
      appBar: const AppAppBar(title: 'Chats'),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(chatsListProvider),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(chatsListProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 280,
                    child: AppEmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'No chats yet',
                      body: 'Open a freelancer or client profile to start a conversation.',
                    ),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(chatsListProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: page.items.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
              itemBuilder: (_, i) {
                final c = page.items[i];
                return _ChatTile(
                  chat: c,
                  myId: me?.id ?? '',
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ChatTile extends ConsumerWidget {
  const _ChatTile({required this.chat, required this.myId});
  final ChatDto chat;
  final String myId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localUnread = ref.watch(chatUnreadIdsProvider).contains(chat.id);
    final hasUnread = localUnread || chat.unreadCount > 0;
    final other = chat.otherParticipant(myId);
    final name = other?['name']?.toString();
    final displayName =
        (name != null && name.isNotEmpty) ? name : 'Chat';
    final imageValue = other?['image']?.toString() ??
        other?['avatar']?.toString() ??
        other?['fileUrl']?.toString();
    final avatarUrl = userImageUrlFromValue(imageValue);
    final last = chat.lastMessage;

    return AppCard(
      onTap: () => GoRouter.of(context).push('/chats/${chat.id}'),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.surfaceContainerHigh,
            backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                ? NetworkImage(avatarUrl!)
                : null,
            child: (avatarUrl == null || avatarUrl.isEmpty)
                ? const Icon(Icons.person, color: AppColors.onSurfaceVariant)
                : null,
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayName,
                        style: AppTypography.bodyMd
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      _fmtTime(last?.createdAt ?? chat.updatedAt),
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        last?.text ?? 'No messages yet',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (hasUnread) ...[
                      if (localUnread)
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: _UnreadDot(),
                        )
                      else if (chat.unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          constraints: const BoxConstraints(minWidth: 20),
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            chat.unreadCount > 9
                                ? '9+'
                                : '${chat.unreadCount}',
                            textAlign: TextAlign.center,
                            style: AppTypography.labelSm
                                .copyWith(color: Colors.white),
                          ),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtTime(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final d = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        return DateFormat.jm().format(d);
      }
      return DateFormat.MMMd().format(d);
    } catch (_) {
      return '';
    }
  }
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: AppColors.error,
        shape: BoxShape.circle,
      ),
    );
  }
}
