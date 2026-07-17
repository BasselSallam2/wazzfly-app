/// Mirrors backend envelope `{status, action, success, statusCode, message, data}`.
class ApiResponse<T> {
  ApiResponse({
    required this.status,
    required this.action,
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  final String status;
  final String action;
  final bool success;
  final int statusCode;
  final String message;
  final T? data;

  static ApiResponse<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Object?)? fromData,
  ) {
    return ApiResponse<T>(
      status: (json['status'] ?? '').toString(),
      action: (json['action'] ?? '').toString(),
      success: (json['success'] as bool?) ?? false,
      statusCode: (json['statusCode'] as num?)?.toInt() ?? 0,
      message: (json['message'] ?? '').toString(),
      data: json['data'] == null
          ? null
          : (fromData != null ? fromData(json['data']) : json['data'] as T?),
    );
  }
}
