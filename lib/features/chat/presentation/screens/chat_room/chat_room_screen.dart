import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/chats_providers.dart';
import '../../controllers/chat_unread_providers.dart';
import 'widgets/chat_composer.dart';
import 'widgets/chat_message_bubble.dart';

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
                          return ChatMessageBubble(message: m, isMine: mine);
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
              ChatComposer(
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
