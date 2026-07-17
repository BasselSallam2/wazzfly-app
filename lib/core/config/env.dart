/// Environment / flavor configuration. Use `--dart-define=API_BASE_URL=...`
/// to override at build time (e.g. local backend on Android emulator:
/// `http://10.0.2.2:3000/api`).
///
/// The backend mounts REST routes at `/api` (see `appUse.ts`: `app.use("/api", …)`),
/// so paths are `{apiBaseUrl}/auth/register`, etc.
///
/// [apiBaseUrl] must include the `/api` prefix. [socketUrl] is the HTTP
/// **origin** only (no `/api`) because Socket.IO attaches to the server root.
class Env {
  Env._();

  static const String _defaultApiBaseUrl =
      'http://gihnf9wbj4rv0gmic1e8rgyo.49.12.67.219.sslip.io/api';

  static const String _override = String.fromEnvironment('API_BASE_URL');
  static const String _socketOverride = String.fromEnvironment('SOCKET_URL');
  /// Must match server `SOCKET_PATH` (default `/socket.io` on the backend).
  static const String _socketPathOverride = String.fromEnvironment('SOCKET_PATH');

  static String get apiBaseUrl {
    if (_override.isNotEmpty) {
      return _normalizeApiBaseUrl(_override);
    }
    return _defaultApiBaseUrl;
  }

  static String get socketUrl {
    if (_socketOverride.isNotEmpty) {
      return _socketOverride;
    }
    return _socketOriginFromApiBase(apiBaseUrl);
  }

  static String get socketPath =>
      _socketPathOverride.isNotEmpty ? _socketPathOverride : '/socket.io';

  /// Trim slashes; if the URL has no path (or `/` only), append `/api`.
  static String _normalizeApiBaseUrl(String raw) {
    var s = raw.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    final uri = Uri.parse(s);
    if (uri.path.isEmpty || uri.path == '/') {
      return '$s/api';
    }
    return s;
  }

  static String _socketOriginFromApiBase(String apiBase) {
    var s = apiBase.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('/api')) {
      return s.substring(0, s.length - 4);
    }
    return s;
  }

  static const bool isDev = !bool.fromEnvironment('dart.vm.product');

  static const Duration httpTimeout = Duration(seconds: 30);
}
