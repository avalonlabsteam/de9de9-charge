import 'dart:io' show SocketException;

import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// Retries transient transport failures with exponential back-off (ported
/// from the De9de9 app).
///
///  * GET / HEAD / OPTIONS are replayed on any transient failure.
///  * Other methods only when the connection itself timed out, i.e. the
///    request never left the phone. A sale is also protected by its
///    idempotency key, but nothing is double-sent on purpose.
///
/// HTTP answers (4xx / 5xx) are never retried here.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this.dio, {
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 400),
  });

  final Dio dio;
  final int maxRetries;
  final Duration baseDelay;

  static const _attemptKey = 'retry.attempt';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final attempt = ((options.extra[_attemptKey] as int?) ?? 0) + 1;
    if (attempt > maxRetries || !_shouldRetry(err)) return handler.next(err);

    options.extra[_attemptKey] = attempt;
    final delay = baseDelay * (1 << (attempt - 1));
    AppLogger.w(
      '[Retry] ${err.type.name} on ${options.method} ${options.path}: '
      'retry $attempt/$maxRetries in ${delay.inMilliseconds} ms',
    );
    await Future<void>.delayed(delay);

    try {
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _shouldRetry(DioException err) {
    final method = err.requestOptions.method.toUpperCase();
    final idempotent =
        method == 'GET' || method == 'HEAD' || method == 'OPTIONS';
    return switch (err.type) {
      DioExceptionType.connectionTimeout => true,
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => idempotent,
      DioExceptionType.unknown => err.error is SocketException && idempotent,
      DioExceptionType.badResponse ||
      DioExceptionType.cancel ||
      DioExceptionType.badCertificate ||
      DioExceptionType.transformTimeout => false,
    };
  }
}
