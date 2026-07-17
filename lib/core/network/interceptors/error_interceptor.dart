import 'package:dio/dio.dart';

import '../../error/failure.dart';

/// Translates DioExceptions into [Failure] and unwraps the
/// `{status, action, success, statusCode, message, data}` envelope on errors.
class ErrorInterceptor extends Interceptor {
  ErrorInterceptor({this.onUnauthorized});

  final void Function()? onUnauthorized;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final code = err.response?.statusCode;
    String message = _baseMessage(err);
    Map<String, String>? fieldErrors;

    final data = err.response?.data;
    if (data is Map<String, dynamic>) {
      final m = data['message'];
      if (m is String && m.isNotEmpty) {
        message = m;
      }
      final errs = data['errors'];
      if (errs is Map<String, dynamic>) {
        fieldErrors = {
          for (final entry in errs.entries) entry.key: entry.value.toString(),
        };
      }
    }

    if (code == 401) {
      onUnauthorized?.call();
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: Failure.unauthorized(message),
        ),
      );
    }

    final failure = Failure(
      message: message,
      statusCode: code,
      fieldErrors: fieldErrors,
    );
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: failure,
      ),
    );
  }

  String _baseMessage(DioException err) {
    final raw = err.message;
    if (raw != null && raw.isNotEmpty && raw != 'null') {
      return raw;
    }
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return 'Cannot reach the server. On the Android emulator use '
          'http://10.0.2.2:3000/api as the API base (not localhost).';
    }
    return 'Network error';
  }
}
