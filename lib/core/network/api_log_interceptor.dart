import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:de9de9_scanner/core/utils/log_sanitizer.dart';
import 'package:dio/dio.dart';

/// Logs every call with its body: the request, then its response or error.
///
/// ```text
/// → POST /api/v1/scanner/visits
/// {
///   "qr": "https://de9de9.dz/app/pro/9e8f…",
///   "latitude": 36.75
/// }
/// ← 200 POST /api/v1/scanner/visits (412 ms)
/// {
///   "visitId": "…",
///   …
/// }
/// ```
///
/// Passwords and tokens are masked ([LogSanitizer]); headers (the Bearer
/// token) are never logged. Added only when `AppConfig.logsEnabled`.
class ApiLogInterceptor extends Interceptor {
  static const _startKey = 'log.start';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    AppLogger.d(
      _withBody('→ ${options.method} ${_target(options)}', options.data),
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    AppLogger.d(
      _withBody(
        '← ${response.statusCode} ${o.method} ${_target(o)}${_took(o)}',
        response.data,
      ),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    final status = err.response?.statusCode ?? 'no answer';
    AppLogger.w(
      _withBody(
        '✕ $status ${o.method} ${_target(o)}${_took(o)} (${err.type.name})',
        err.response?.data,
      ),
    );
    handler.next(err);
  }

  static String _withBody(String line, Object? data) {
    final body = LogSanitizer.format(data);
    return body == null ? line : '$line\n$body';
  }

  /// Path and query, without the host.
  static String _target(RequestOptions o) {
    final uri = o.uri;
    return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  }

  static String _took(RequestOptions o) {
    final start = o.extra[_startKey];
    if (start is! DateTime) return '';
    return ' (${DateTime.now().difference(start).inMilliseconds} ms)';
  }
}
