import 'package:dio/dio.dart';

import 'failure.dart';

/// Snackbar / dialog copy from [AsyncValue] / [DioException] errors.
String userFacingErrorMessage(Object? error) {
  if (error == null) {
    return 'Something went wrong';
  }
  if (error is Failure) {
    return error.message;
  }
  if (error is DioException) {
    final inner = error.error;
    if (inner is Failure) {
      return inner.message;
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Cannot reach the server. Use http://10.0.2.2:3000/api on the '
          'Android emulator (REST is under /api; not localhost), and ensure '
          'the backend is running on your computer.';
    }
    if (error.message != null &&
        error.message!.isNotEmpty &&
        error.message != 'null') {
      return error.message!;
    }
    return 'Network error. Check your connection and API URL.';
  }
  return error.toString();
}
