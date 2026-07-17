import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  SecureStorage(this._s);

  final FlutterSecureStorage _s;

  static const _kToken = 'auth_token';
  static const _kUser = 'auth_user_json';

  Future<void> setToken(String token) =>
      _s.write(key: _kToken, value: token);

  Future<String?> getToken() => _s.read(key: _kToken);

  Future<void> setUserJson(String json) => _s.write(key: _kUser, value: json);

  Future<String?> getUserJson() => _s.read(key: _kUser);

  Future<void> clear() async {
    await _s.delete(key: _kToken);
    await _s.delete(key: _kUser);
  }
}

final secureStorageProvider = Provider<SecureStorage>((ref) {
  const opts = AndroidOptions(encryptedSharedPreferences: true);
  return SecureStorage(const FlutterSecureStorage(aOptions: opts));
});
