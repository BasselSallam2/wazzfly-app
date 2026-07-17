import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/chat_dtos.dart';
import '../controllers/chats_providers.dart';
import '../controllers/chat_unread_providers.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId});
  final String chatId;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  bool _wasTyping = false;

  @override
  void initState() {
    super.initState();
    ref.read(currentOpenChatIdProvider.notifier).state = widget.chatId;
    ref.read(chatUnreadIdsProvider.notifier).clear(widget.chatId);
    _input.addListener(_onInputChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(chatRoomProvider(widget.chatId).notifier).markSeen();
    });
  }

  void _onInputChanged() {
    final isTyping = _input.text.trim().isNotEmpty;
    if (isTyping != _wasTyping) {
      _wasTyping = isTyping;
      ref.read(chatRoomProvider(widget.chatId).notifier).notifyTyping(isTyping);
    }
  }

  @override
  void dispose() {
    if (ref.read(currentOpenChatIdProvider) == widget.chatId) {
      ref.read(currentOpenChatIdProvider.notifier).state = null;
    }
    _input.removeListener(_onInputChanged);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent + 80,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    try {
      await ref
          .read(chatRoomProvider(widget.chatId).notifier)
          .send(text: text);
      if (mounted) _input.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (_) {
      // Input kept; failed bubble shown by ChatRoomController
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final async = ref.watch(chatRoomProvider(widget.chatId));

    return AppScaffold(
      appBar: AppAppBar(
        title: async.maybeWhen(
          data: (s) {
            final other = s.chat.otherParticipant(me?.id ?? '');
            return other?['name']?.toString() ?? 'Chat';
          },
          orElse: () => 'Chat',
        ),
      ),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(chatRoomProvider(widget.chatId)),
        ),
        data: (s) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _scrollToBottom());
          return Column(
            children: [
              Expanded(
                child: s.messages.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.chat_bubble_outline,
                        title: 'Say hello',
                        body: 'Be the first to send a message.',
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: s.messages.length,
                        itemBuilder: (_, i) {
                          final m = s.messages[i];
                          final myId = me?.id;
                          final mine =
                              myId != null && m.senderId == myId;
                          return _MessageBubble(message: m, isMine: mine);
                        },
                      ),
              ),
              if (s.typingUserIds.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'typing…',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              _Composer(
                controller: _input,
                onSend: _send,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});
  final ChatMessageDto message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final color = isMine ? AppColors.primary : AppColors.surfaceContainerHigh;
    final fg = isMine ? Colors.white : AppColors.onSurface;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isMine ? 14 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 14),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(message.text, style: AppTypography.bodyMd.copyWith(color: fg)),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _fmt(message.createdAt),
                  style: AppTypography.labelSm.copyWith(
                    color: fg.withValues(alpha: 0.7),
                  ),
                ),
                if (isMine) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.failed
                        ? Icons.error_outline
                        : message.pending
                            ? Icons.access_time
                            : message.seenBy.isNotEmpty
                                ? Icons.done_all
                                : Icons.check,
                    size: 14,
                    color: fg.withValues(alpha: 0.85),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    if (iso.isEmpty) return '';
    try {
      return DateFormat.jm().format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return '';
    }
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.onSend});
  final TextEditingController controller;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: 'Message…',
                  filled: true,
                  fillColor: AppColors.surfaceContainerHigh,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const Gap(AppSpacing.sm),
            Material(
              color: AppColors.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onSend,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.send, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
