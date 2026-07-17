import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config/env.dart';
import '../storage/secure_storage.dart';

/// Singleton-ish Socket.IO client. Connects after login (with bearer token)
/// and stays alive across the app session.
class SocketClient {
  SocketClient(this._storage);
  final SecureStorage _storage;

  io.Socket? _socket;
  String? _connectedToken;

  final _connState = StreamController<bool>.broadcast();
  Stream<bool> get connectionState => _connState.stream;
  bool get isConnected => _socket?.connected ?? false;

  io.Socket? get raw => _socket;

  Future<void> connect() async {
    final token = await _storage.getToken();
    if (token == null || token.isEmpty) return;
    if (_socket != null && _connectedToken == token) {
      if (!(_socket!.connected)) _socket!.connect();
      return;
    }

    await disconnect();
    _connectedToken = token;
    _socket = io.io(
      Env.socketUrl,
      io.OptionBuilder()
          // Match admin (socket.io-client): lets mobile fall back to polling
          // if the WebSocket path is blocked on the device or network.
          .setPath(Env.socketPath)
          .setTransports(['websocket', 'polling'])
          .disableAutoConnect()
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1500)
          .build(),
    );

    _socket!
      ..onConnect((_) => _connState.add(true))
      ..onDisconnect((_) => _connState.add(false))
      ..onConnectError((_) => _connState.add(false))
      ..onError((_) => _connState.add(false))
      ..connect();
  }

  /// Waits until the socket is actually connected. [connect] only starts the
  /// handshake; without this, `emit('chat:join')` can run too early and the
  /// client never receives `chat:message` from the server room.
  Future<void> whenConnected({
    Duration timeout = const Duration(seconds: 25),
  }) async {
    await connect();
    if (_socket == null) return;
    if (isConnected) return;
    try {
      await connectionState
          .firstWhere((c) => c)
          .timeout(timeout);
    } on TimeoutException {
      if (isConnected) return;
    }
  }

  Future<void> disconnect() async {
    _socket?.dispose();
    _socket = null;
    _connectedToken = null;
    _connState.add(false);
  }

  void emit(String event, [Object? data]) {
    if (_socket == null) return;
    if (data == null) {
      _socket!.emit(event);
    } else {
      _socket!.emit(event, data);
    }
  }

  /// Listen to a server event. Returns a disposer to cancel.
  void Function() on(String event, void Function(dynamic data) handler) {
    final sock = _socket;
    if (sock == null) return () {};
    sock.on(event, handler);
    return () => sock.off(event, handler);
  }
}

final socketClientProvider = Provider<SocketClient>((ref) {
  final c = SocketClient(ref.watch(secureStorageProvider));
  ref.onDispose(c.disconnect);
  return c;
});
