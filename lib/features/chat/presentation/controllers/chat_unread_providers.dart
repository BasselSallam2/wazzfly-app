import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/socket/socket_client.dart';
import '../../data/dtos/chat_dtos.dart';
import 'chats_providers.dart';

/// ChatId currently open in [ChatRoomScreen] — do not mark those messages as "unread" for list badge.
final currentOpenChatIdProvider = StateProvider<String?>(
  (ref) => null,
);

/// Chats with at least one new incoming message the user has not "seen" in the list (cleared on open).
class ChatUnreadIds extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void addUnread(String chatId) {
    if (chatId.isEmpty) return;
    state = {...state, chatId};
  }

  void clear(String chatId) {
    if (!state.contains(chatId)) return;
    state = {...state}..remove(chatId);
  }

  void clearAll() {
    state = <String>{};
  }
}

final chatUnreadIdsProvider =
    NotifierProvider<ChatUnreadIds, Set<String>>(ChatUnreadIds.new);

/// Registers a global [chat:message] listener so the chats list can show an unread flag
/// for messages the user receives while not in that chat room. Cleared when the room is opened.
///
/// Waits until [SocketClient] has created the underlying socket (after login bootstrap) so we
/// never register on a null client — which could mis-handle events on fast rebuilds.
final chatGlobalUnreadListenerProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<AuthState>>(
    authControllerProvider,
    (_, next) {
      if (next.valueOrNull?.user == null) {
        ref.read(chatUnreadIdsProvider.notifier).clearAll();
      }
    },
  );

  final me = ref.watch(authControllerProvider).valueOrNull?.user;
  if (me == null) {
    return;
  }

  final socket = ref.watch(socketClientProvider);
  final meId = me.id;

  var disposed = false;
  final disposeFns = <void Function()>[];

  ref.onDispose(() {
    disposed = true;
    for (final f in disposeFns) {
      f();
    }
  });

  void onIncomingMessage(dynamic data) {
    if (disposed) return;
    try {
      if (data is! Map) return;
      final j = Map<String, dynamic>.from(data);
      final chatId = j['chatId']?.toString();
      if (chatId == null || chatId.isEmpty) {
        return;
      }

      final openId = ref.read(currentOpenChatIdProvider);
      if (openId == chatId) {
        return;
      }

      final nested = j['message'];
      final Map<String, dynamic> messageMap = nested is Map
          ? Map<String, dynamic>.from(nested)
          : j;
      final senderId = ChatMessageDto.fromJson(messageMap).senderId;
      if (senderId == null || senderId == meId) {
        return;
      }

      ref.read(chatUnreadIdsProvider.notifier).addUnread(chatId);
      ref.invalidate(chatsListProvider);
    } catch (_) {
      // ignore bad payloads
    }
  }

  Future<void> attach() async {
    try {
      await socket.whenConnected();
    } catch (_) {
      return;
    }
    if (disposed) return;
    try {
      disposeFns.add(socket.on('chat:message', onIncomingMessage));
    } catch (_) {
      // Socket not ready or plugin edge case — unread badges may miss until next session.
    }
  }

  scheduleMicrotask(attach);
});
