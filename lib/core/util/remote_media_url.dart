import '../config/env.dart';

/// `GET {apiBaseUrl}/upload/stream/{key}` — matches backend
/// [upload.route.ts](`router.get("/stream/*", ...)`), no `protect`.
String uploadStreamUrlFromKey(String key) {
  var k = key.trim();
  if (k.startsWith('/')) {
    k = k.substring(1);
  }
  var base = Env.apiBaseUrl;
  if (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }
  return '$base/upload/stream/$k';
}

/// Milestone attachment: always use [uploadStreamUrlFromKey] (same contract as avatars).
/// Accepts the object `key` from upload. If legacy rows store a public `https` URL, the
/// path is used as a best-effort key so the stream endpoint is used instead of the raw URL.
String? milestoneDeliveryStreamUrlFromValue(String? value) {
  final v = value?.trim();
  if (v == null || v.isEmpty) {
    return null;
  }
  if (v.startsWith('http://') || v.startsWith('https://')) {
    final uri = Uri.tryParse(v);
    if (uri == null) {
      return null;
    }
    var path = uri.path;
    if (path.startsWith('/')) {
      path = path.substring(1);
    }
    if (path.isEmpty) {
      return null;
    }
    return uploadStreamUrlFromKey(path);
  }
  return uploadStreamUrlFromKey(v);
}

/// Resolve an avatar/image value that can be either a direct URL or an object
/// key returned from `/upload`.
String? userImageUrlFromValue(String? value) {
  final v = value?.trim();
  if (v == null || v.isEmpty) {
    return null;
  }
  if (v.startsWith('http://') || v.startsWith('https://')) {
    return v;
  }
  return uploadStreamUrlFromKey(v);
}

/// Image URL for a certificate map from the user API: prefers stream by `key`,
/// else `image` or `fileUrl` (direct R2 URL from upload).
String? certificateImageUrlFromMap(Map<String, dynamic> c) {
  final key = c['key'] as String?;
  if (key != null && key.isNotEmpty) {
    return uploadStreamUrlFromKey(key);
  }
  final u = c['image'] as String? ?? c['fileUrl'] as String?;
  if (u != null && u.isNotEmpty) {
    return u;
  }
  return null;
}
