import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/env.dart';
import '../storage/secure_storage.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/locale_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

/// Side-channel called by [ErrorInterceptor] when we receive 401, so the auth
/// controller can clear state without an import cycle.
final unauthorizedSignal = ValueNotifier<int>(0);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: Env.httpTimeout,
      sendTimeout: Env.httpTimeout,
      receiveTimeout: Env.httpTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      responseType: ResponseType.json,
      validateStatus: (s) => s != null && s >= 200 && s < 300,
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(storage),
    LocaleInterceptor(() {
      try {
        final ctx = WidgetsBinding.instance.rootElement;
        if (ctx == null) return const Locale('en');
        return Localizations.localeOf(ctx);
      } catch (_) {
        return const Locale('en');
      }
    }),
    RetryInterceptor(dio: dio),
    ErrorInterceptor(
      onUnauthorized: () => unauthorizedSignal.value++,
    ),
    if (Env.isDev)
      PrettyDioLogger(
        requestHeader: false,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        compact: true,
        maxWidth: 100,
      ),
  ]);

  return dio;
});
