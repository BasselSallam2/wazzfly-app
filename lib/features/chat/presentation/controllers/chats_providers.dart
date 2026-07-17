import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/socket/socket_client.dart';
import '../../../../shared/models/paginated.dart';
import '../../data/datasources/chat_remote_ds.dart';
import '../../data/dtos/chat_dtos.dart';

final chatRemoteDsProvider = Provider<ChatRemoteDs>(
  (ref) => ChatRemoteDs(ref.watch(dioProvider)),
);

final chatsListProvider = FutureProvider.autoDispose<Paginated<ChatDto>>(
  (ref) => ref.watch(chatRemoteDsProvider).list(
        query: ChatRemoteDs.listQuery(),
      ),
);

class ChatRoomState {
  const ChatRoomState({
    required this.chat,
    required this.messages,
    this.typingUserIds = const {},
  });

  final ChatDto chat;
  final List<ChatMessageDto> messages;
  final Set<String> typingUserIds;

  ChatRoomState copyWith({
    ChatDto? chat,
    List<ChatMessageDto>? messages,
    Set<String>? typingUserIds,
  }) =>
      ChatRoomState(
        chat: chat ?? this.chat,
        messages: messages ?? this.messages,
        typingUserIds: typingUserIds ?? this.typingUserIds,
      );
}

class ChatRoomController extends AutoDisposeFamilyAsyncNotifier<ChatRoomState, String> {
  late final ChatRemoteDs _ds;
  late final SocketClient _socket;

  final List<void Function()> _disposers = [];
  Timer? _typingTimer;

  @override
  Future<ChatRoomState> build(String chatId) async {
    _ds = ref.watch(chatRemoteDsProvider);
    _socket = ref.watch(socketClientProvider);

    await _socket.whenConnected();

    final chat = await _ds.getOne(chatId);
    final msgs = await _ds.messages(chatId);

    void joinRoom() {
      _socket.emit('chat:join', {'chatId': chatId});
    }

    joinRoom();
    _disposers.add(_socket.on('chat:message', _onIncomingMessage));
    _disposers.add(_socket.on('chat:typing', _onTyping));
    _disposers.add(_socket.on('chat:seen', _onSeen));
    final sub = _socket.connectionState.listen((connected) {
      if (connected) joinRoom();
    });
    _disposers.add(() {
      unawaited(sub.cancel());
    });

    ref.onDispose(() {
      _typingTimer?.cancel();
      _socket.emit('chat:leave', {'chatId': chatId});
      for (final d in _disposers) {
        d();
      }
    });

    return ChatRoomState(chat: chat, messages: msgs.items);
  }

  void _onIncomingMessage(dynamic data) {
    try {
      if (data is! Map) return;
      final j = Map<String, dynamic>.from(data);
      if (j['chatId']?.toString() != arg && j['chat']?.toString() != arg) {
        return;
      }
      final nested = j['message'];
      final Map<String, dynamic> messageMap = nested is Map
          ? Map<String, dynamic>.from(nested)
          : Map<String, dynamic>.from(j);
      final msg = ChatMessageDto.fromJson(messageMap);
      final prev = state.valueOrNull;
      if (prev == null) return;
      if (prev.messages.any((m) => m.id == msg.id)) return;

      final meId = ref.read(authControllerProvider).valueOrNull?.user?.id;
      if (meId != null && msg.senderId == meId) {
        final pendingIdx = prev.messages
            .indexWhere((m) => m.id.startsWith('tmp-') && m.text == msg.text);
        if (pendingIdx != -1) {
          final next = [...prev.messages];
          next[pendingIdx] = msg;
          state = AsyncData(prev.copyWith(messages: next));
          ref.invalidate(chatsListProvider);
          return;
        }
      }

      state = AsyncData(prev.copyWith(messages: [...prev.messages, msg]));
      ref.invalidate(chatsListProvider);
    } catch (_) {
      // Malformed or unexpected socket payload; avoid breaking the room.
    }
  }

  void _onTyping(dynamic data) {
    if (data is! Map) return;
    final j = Map<String, dynamic>.from(data);
    if (j['chatId']?.toString() != arg) return;
    final uid = j['userId']?.toString();
    if (uid == null) return;
    final isTyping = j['isTyping'] == true || j['typing'] == true;
    final prev = state.valueOrNull;
    if (prev == null) return;
    final s = {...prev.typingUserIds};
    if (isTyping) {
      s.add(uid);
    } else {
      s.remove(uid);
    }
    state = AsyncData(prev.copyWith(typingUserIds: s));
  }

  void _onSeen(dynamic data) {
    if (data is! Map) return;
    final j = Map<String, dynamic>.from(data);
    if (j['chatId']?.toString() != arg) return;
    final uid = j['userId']?.toString();
    if (uid == null) return;
    final prev = state.valueOrNull;
    if (prev == null) return;
    final updated = prev.messages.map((m) {
      if (m.seenBy.contains(uid)) return m;
      return m.copyWith(seenBy: [...m.seenBy, uid]);
    }).toList();
    state = AsyncData(prev.copyWith(messages: updated));
  }

  Future<void> send({required String text, List<String> attachments = const []}) async {
    final prev = state.valueOrNull;
    if (prev == null) return;
    final meId = ref.read(authControllerProvider).valueOrNull?.user?.id;
    final tempId = 'tmp-${DateTime.now().microsecondsSinceEpoch}';
    final optimistic = ChatMessageDto(
      id: tempId,
      text: text,
      createdAt: DateTime.now().toIso8601String(),
      senderId: meId,
      attachments: attachments,
      pending: true,
    );
    state = AsyncData(prev.copyWith(messages: [...prev.messages, optimistic]));

    try {
      final saved = await _ds.sendMessage(
        chatId: arg,
        text: text,
        attachments: attachments,
      );
      final cur = state.valueOrNull;
      if (cur == null) return;
      final next = cur.messages
          .map((m) => m.id == tempId ? saved : m)
          .toList();
      state = AsyncData(cur.copyWith(messages: next));
      ref.invalidate(chatsListProvider);
    } catch (e) {
      final cur = state.valueOrNull;
      if (cur == null) rethrow;
      final next = cur.messages
          .map((m) => m.id == tempId ? m.copyWith(failed: true, pending: false) : m)
          .toList();
      state = AsyncData(cur.copyWith(messages: next));
      rethrow;
    }
  }

  void notifyTyping(bool isTyping) {
    _typingTimer?.cancel();
    _socket.emit('chat:typing', {'chatId': arg, 'isTyping': isTyping});
    if (isTyping) {
      _typingTimer = Timer(const Duration(seconds: 3), () {
        _socket.emit('chat:typing', {'chatId': arg, 'isTyping': false});
      });
    }
  }

  void markSeen() {
    _socket.emit('chat:seen', {'chatId': arg});
  }
}

final chatRoomProvider = AutoDisposeAsyncNotifierProviderFamily<
    ChatRoomController, ChatRoomState, String>(
  ChatRoomController.new,
);

class OpenChatController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<ChatDto> openWith(String otherUserId) async {
    state = const AsyncLoading();
    final res =
        await ref.read(chatRemoteDsProvider).openWith(otherUserId);
    state = const AsyncData(null);
    ref.invalidate(chatsListProvider);
    return res;
  }
}

final openChatProvider =
    AutoDisposeAsyncNotifierProvider<OpenChatController, void>(
  OpenChatController.new,
);
