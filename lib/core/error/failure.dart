/// Application-level error type. UI layers consume this; data layer maps
/// `DioException` → `Failure` via `ErrorInterceptor`.
class Failure implements Exception {
  Failure({
    required this.message,
    this.statusCode,
    this.code,
    this.fieldErrors,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final Map<String, String>? fieldErrors;

  factory Failure.network(String message) =>
      Failure(message: message, code: 'network');

  factory Failure.unauthorized([String message = 'Session expired']) =>
      Failure(message: message, statusCode: 401, code: 'unauthorized');

  factory Failure.notFound([String message = 'Not found']) =>
      Failure(message: message, statusCode: 404, code: 'not_found');

  factory Failure.server(String message, {int? statusCode}) =>
      Failure(message: message, statusCode: statusCode, code: 'server');

  factory Failure.unknown(Object e) =>
      Failure(message: e.toString(), code: 'unknown');

  @override
  String toString() => 'Failure($code/$statusCode): $message';
}
