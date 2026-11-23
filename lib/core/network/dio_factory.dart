import 'package:de9de9_scanner/core/config/app_config.dart';
import 'package:de9de9_scanner/core/network/api_log_interceptor.dart';
import 'package:dio/dio.dart';

/// Names of the [Dio] instances registered in the service locator.
abstract final class DioName {
  /// No auth: login.
  static const public = 'dio.public';

  /// Bearer token, refresh on 401, suspension handling.
  static const authorized = 'dio.authorized';

  /// No interceptors at all: the token refresh itself.
  static const bare = 'dio.bare';
}

abstract final class DioFactory {
  /// A [Dio] on the scanner API. Deliberately sends **no** `X-App-Version` /
  /// `X-App-Platform`: the force-update gate skips `/api/v1/scanner/*`.
  static Dio create(AppConfig config) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: const {'accept': 'application/json'},
      ),
    );
    if (config.logsEnabled) dio.interceptors.add(ApiLogInterceptor());
    return dio;
  }
}
