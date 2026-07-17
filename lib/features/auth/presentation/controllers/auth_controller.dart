import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/socket/socket_client.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../shared/models/user.dart';
import '../../data/datasources/auth_remote_ds.dart';
import '../../data/dtos/auth_dtos.dart';

/// True when the thrown value represents a 401 from [ErrorInterceptor].
bool _failureIsUnauthorized(Object e) {
  if (e is! DioException) {
    return false;
  }
  final err = e.error;
  return err is Failure &&
      (err.statusCode == 401 || err.code == 'unauthorized');
}

final authRemoteDsProvider = Provider<AuthRemoteDs>(
  (ref) => AuthRemoteDs(ref.watch(dioProvider)),
);

class AuthState {
  const AuthState({this.user, this.bootstrapped = false});
  final UserDto? user;
  final bool bootstrapped;

  bool get isAuthenticated => user != null;

  AuthState copyWith({UserDto? user, bool? bootstrapped, bool clearUser = false}) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        bootstrapped: bootstrapped ?? this.bootstrapped,
      );
}

class AuthController extends AsyncNotifier<AuthState> {
  late final SecureStorage _storage;
  late final AuthRemoteDs _remote;
  late final SocketClient _socket;

  @override
  Future<AuthState> build() async {
    _storage = ref.watch(secureStorageProvider);
    _remote = ref.watch(authRemoteDsProvider);
    _socket = ref.watch(socketClientProvider);

    unawaited(_listenUnauthorized());

    String? token;
    try {
      token = await _storage.getToken();
    } catch (_) {
      return const AuthState(bootstrapped: true);
    }
    if (token == null || token.isEmpty) {
      return const AuthState(bootstrapped: true);
    }

    String? cachedJson;
    try {
      cachedJson = await _storage.getUserJson();
    } catch (_) {
      cachedJson = null;
    }
    UserDto? cached;
    if (cachedJson != null) {
      try {
        cached = UserDto.fromJson(
          (jsonDecode(cachedJson) as Map).cast<String, dynamic>(),
        );
      } catch (_) {}
    }

    return _hydrateUserFromToken(cached);
  }

  /// Validates token with `GET /user/me`, with one retry and safe cache use on network-only failure.
  Future<AuthState> _hydrateUserFromToken(UserDto? cached) async {
    try {
      final fresh = await _remote.me();
      await _storage.setUserJson(jsonEncode(fresh.toJson()));
      unawaited(_socket.connect());
      return AuthState(user: fresh, bootstrapped: true);
    } catch (e) {
      if (_failureIsUnauthorized(e)) {
        await _storage.clear();
        await _socket.disconnect();
        return const AuthState(bootstrapped: true);
      }
      try {
        final fresh = await _remote.me();
        await _storage.setUserJson(jsonEncode(fresh.toJson()));
        unawaited(_socket.connect());
        return AuthState(user: fresh, bootstrapped: true);
      } catch (e2) {
        if (_failureIsUnauthorized(e2)) {
          await _storage.clear();
          await _socket.disconnect();
          return const AuthState(bootstrapped: true);
        }
        if (cached != null) {
          unawaited(_socket.connect());
          return AuthState(user: cached, bootstrapped: true);
        }
        return const AuthState(bootstrapped: true);
      }
    }
  }

  Future<void> _listenUnauthorized() async {
    unauthorizedSignal.addListener(() async {
      await _storage.clear();
      await _socket.disconnect();
      state = const AsyncData(AuthState(bootstrapped: true));
    });
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _remote.login(
        LoginRequest(email: email.trim(), password: password),
      );
      await _storage.setToken(res.token);
      final user = await _userAfterTokenSet(fallback: res.user);
      await _storage.setUserJson(jsonEncode(user.toJson()));
      unawaited(_socket.connect());
      return AuthState(user: user, bootstrapped: true);
    });
  }

  Future<RegisterPendingResponse> registerClient(RegisterClientRequest body) async {
    return _remote.registerClient(body);
  }

  Future<RegisterPendingResponse> registerFreelancer(
    RegisterFreelancerRequest body,
  ) async {
    return _remote.registerFreelancer(body);
  }

  Future<void> verifySignup({
    required String userId,
    required String otp,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final res = await _remote.verifySignup(userId: userId, otp: otp);
      await _storage.setToken(res.token);
      final user = await _userAfterTokenSet(fallback: res.user);
      await _storage.setUserJson(jsonEncode(user.toJson()));
      unawaited(_socket.connect());
      return AuthState(user: user, bootstrapped: true);
    });
  }

  Future<void> resendOtp(String userId) async {
    await _remote.resendOtp(userId);
  }

  /// Prefer canonical profile from `GET /user/me` after the token is stored.
  Future<UserDto> _userAfterTokenSet({required UserDto fallback}) async {
    try {
      return await _remote.me();
    } catch (e) {
      if (_failureIsUnauthorized(e)) {
        await _storage.clear();
        rethrow;
      }
      return fallback;
    }
  }

  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {}
    await _socket.disconnect();
    await _storage.clear();
    state = const AsyncData(AuthState(bootstrapped: true));
  }

  Future<void> refreshMe() async {
    final current = state.value;
    if (current == null) {
      return;
    }
    try {
      final fresh = await _remote.me();
      await _storage.setUserJson(jsonEncode(fresh.toJson()));
      state = AsyncData(current.copyWith(user: fresh));
    } catch (e) {
      if (_failureIsUnauthorized(e)) {
        await _storage.clear();
        await _socket.disconnect();
        state = const AsyncData(AuthState(bootstrapped: true));
      }
    }
  }

  Future<void> updatePassword(UpdatePasswordRequest body) async {
    await _remote.updatePassword(body);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);
