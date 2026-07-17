import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../data/dtos/chat_dtos.dart';
import '../../../controllers/chat_unread_providers.dart';
import 'unread_dot.dart';

class ChatTile extends ConsumerWidget {
  const ChatTile({super.key, required this.chat, required this.myId});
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
                          child: UnreadDot(),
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
