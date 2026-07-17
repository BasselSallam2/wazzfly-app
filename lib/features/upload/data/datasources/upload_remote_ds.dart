import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';

class UploadResult {
  UploadResult({
    required this.id,
    required this.url,
    required this.key,
    required this.mimeType,
    required this.size,
  });

  final String id;
  final String url;
  final String key;
  final String mimeType;
  final int size;

  factory UploadResult.fromJson(Map<String, dynamic> j) => UploadResult(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        url: (j['url'] ?? '').toString(),
        key: (j['key'] ?? '').toString(),
        mimeType: (j['mimeType'] ?? '').toString(),
        size: (j['size'] as num?)?.toInt() ?? 0,
      );
}

class UploadRemoteDs {
  UploadRemoteDs(this._dio);
  final Dio _dio;

  Future<UploadResult> uploadFile({
    required String filePath,
    String? folder,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath),
      if (folder != null) 'folder': folder,
    });
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.upload,
      data: form,
      options: Options(contentType: 'multipart/form-data'),
    );
    return UploadResult.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }
}
