import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.initialBackoff = const Duration(milliseconds: 400),
  });

  final Dio dio;
  final int maxRetries;
  final Duration initialBackoff;

  static const _retryKey = 'retry_count';

  bool _retryable(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return true;
    }
    final code = e.response?.statusCode;
    if (code == null) return false;
    return code >= 500 && code < 600;
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final method = err.requestOptions.method.toUpperCase();
    final isIdempotent = method == 'GET' || method == 'HEAD';
    if (!isIdempotent || !_retryable(err)) {
      return handler.next(err);
    }

    final tries = (err.requestOptions.extra[_retryKey] as int?) ?? 0;
    if (tries >= maxRetries) return handler.next(err);

    final wait = initialBackoff * (1 << tries);
    await Future<void>.delayed(wait);

    final newOptions = err.requestOptions.copyWith(
      extra: {...err.requestOptions.extra, _retryKey: tries + 1},
    );

    try {
      final response = await dio.fetch<dynamic>(newOptions);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
