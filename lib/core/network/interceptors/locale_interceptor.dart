import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

class LocaleInterceptor extends Interceptor {
  LocaleInterceptor(this._localeOf);
  final Locale Function() _localeOf;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      options.headers['Accept-Language'] = _localeOf().languageCode;
    } catch (_) {
      options.headers['Accept-Language'] = 'en';
    }
    handler.next(options);
  }
}
