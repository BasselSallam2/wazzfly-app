import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../core/socket/socket_client.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/datasources/notifications_remote_ds.dart';
import '../../data/dtos/notification_dto.dart';

final notificationsRemoteDsProvider = Provider<NotificationsRemoteDs>(
  (ref) => NotificationsRemoteDs(ref.watch(dioProvider)),
);

class NotificationsController
    extends AutoDisposeAsyncNotifier<List<NotificationDto>> {
  NotificationsRemoteDs? _ds;
  SocketClient? _socket;
  void Function()? _disposeSocket;

  @override
  Future<List<NotificationDto>> build() async {
    final user = ref.watch(
      authControllerProvider.select((a) => a.valueOrNull?.user),
    );
    _disposeSocket?.call();
    _disposeSocket = null;
    _ds = null;
    _socket = null;
    if (user == null) {
      return [];
    }

    _ds = ref.watch(notificationsRemoteDsProvider);
    _socket = ref.watch(socketClientProvider);

    _disposeSocket = _socket!.on('notify:created', _onIncoming);
    ref.onDispose(() => _disposeSocket?.call());

    final page = await _ds!.list(query: Q().sort('-createdAt').limit(50));
    return page.items;
  }

  void _onIncoming(dynamic data) {
    if (data is! Map) return;
    final raw = (data['notification'] is Map)
        ? data['notification']
        : data;
    final n = NotificationDto.fromJson((raw as Map).cast<String, dynamic>());
    final cur = state.valueOrNull;
    if (cur == null) return;
    if (cur.any((e) => e.id == n.id)) return;
    state = AsyncData([n, ...cur]);
  }

  Future<void> markRead(String id) async {
    final ds = _ds;
    if (ds == null) {
      return;
    }
    final cur = state.valueOrNull;
    if (cur != null) {
      state = AsyncData([
        for (final n in cur) n.id == id ? n.copyWith(read: true) : n,
      ]);
    }
    try {
      await ds.markRead(id);
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    final ds = _ds;
    if (ds == null) {
      return;
    }
    final cur = state.valueOrNull;
    if (cur != null) {
      state = AsyncData([for (final n in cur) n.copyWith(read: true)]);
    }
    try {
      await ds.markAllRead();
    } catch (_) {}
  }

  Future<void> remove(String id) async {
    final ds = _ds;
    if (ds == null) {
      return;
    }
    final cur = state.valueOrNull;
    if (cur != null) {
      state = AsyncData([for (final n in cur) if (n.id != id) n]);
    }
    try {
      await ds.delete(id);
    } catch (_) {}
  }

  Future<void> refresh() async {
    final ds = _ds;
    if (ds == null) {
      return;
    }
    final page = await ds.list(query: Q().sort('-createdAt').limit(50));
    state = AsyncData(page.items);
  }
}

final notificationsProvider = AutoDisposeAsyncNotifierProvider<
    NotificationsController, List<NotificationDto>>(
  NotificationsController.new,
);

final unreadCountProvider = Provider.autoDispose<int>(
  (ref) =>
      ref.watch(notificationsProvider).valueOrNull?.where((n) => !n.read).length ??
      0,
);
