import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// Turns whatever a data source threw into an [AppFailure].
///
/// The one place that reads the scanner's error envelope
/// `{ "success": false, "code": "…", "message": "…" }`.
abstract final class FailureMapper {
  /// Longer than this, a "message" is a dump (an HTML page, a trace), not a
  /// sentence for the agent.
  static const _longestMessage = 300;

  /// The failure for [error], logged with what led to it: the request, the
  /// server's answer and the decision taken. [operation] names the call in
  /// the log (`login`, `startVisit`…).
  static AppFailure fromError(
    Object error, {
    StackTrace? stackTrace,
    String? operation,
  }) {
    final failure = _map(error);
    _log(error, failure, stackTrace: stackTrace, operation: operation);
    return failure;
  }

  static AppFailure _map(Object error) {
    if (error is DioException) return _fromDio(error);
    if (error is SessionEndedException) return _sessionEnded(error);
    if (error is SocketException) return _network;
    if (error is TimeoutException) return _timeout;
    return const AppFailure(
      kind: FailureKind.unexpected,
      message: AppStrings.errorGeneric,
    );
  }

  /// A refused answer: [status] and its decoded [data].
  static AppFailure fromResponse(int? status, Object? data) {
    final envelope = readEnvelope(data);
    final code = envelope.code;
    final serverMessage = envelope.message;

    if (status != null && status >= 500) {
      return AppFailure(
        kind: FailureKind.server,
        code: code,
        message: serverMessage ?? AppStrings.errorServer,
        statusCode: status,
      );
    }
    // An empty 401 comes from the JWT middleware: the interceptor already
    // tried a refresh, so the session is over. A SESSION_* code says why.
    if (status == HttpStatus.unauthorized &&
        (code == ApiErrorCode.unknown || code.endsSession)) {
      return AppFailure(
        kind: FailureKind.sessionExpired,
        code: code,
        message: serverMessage ?? AppStrings.errorSessionExpired,
        statusCode: status,
      );
    }
    return AppFailure(
      kind: FailureKind.api,
      code: code,
      message: serverMessage ?? messageFor(code),
      statusCode: status,
    );
  }

  /// The `code` and `message` of an error answer, when it has them.
  static ({ApiErrorCode code, String? message}) readEnvelope(Object? data) {
    var body = data;
    if (body is String && body.trimLeft().startsWith('{')) {
      try {
        body = jsonDecode(body);
      } on FormatException {
        body = null;
      }
    }
    if (body is! Map) return (code: ApiErrorCode.unknown, message: null);

    final rawMessage = body['message'];
    final message =
        rawMessage is String &&
            rawMessage.trim().isNotEmpty &&
            rawMessage.length <= _longestMessage
        ? rawMessage.trim()
        : null;
    return (code: ApiErrorCode.parse(body['code']), message: message);
  }

  /// The French text for [code] when the server said nothing usable.
  static String messageFor(ApiErrorCode code) => switch (code) {
    ApiErrorCode.invalidCredentials => AppStrings.errorInvalidCredentials,
    ApiErrorCode.lockedOut => AppStrings.errorLockedOut,
    ApiErrorCode.accountSuspended => AppStrings.errorAccountSuspended,
    ApiErrorCode.qrInvalid => AppStrings.errorQrInvalid,
    ApiErrorCode.proNotFound => AppStrings.errorProNotFound,
    ApiErrorCode.proUnavailable => AppStrings.errorProUnavailable,
    ApiErrorCode.proEntreprise => AppStrings.errorProEntreprise,
    ApiErrorCode.visitNotFound => AppStrings.errorVisitNotFound,
    ApiErrorCode.visitExpired => AppStrings.errorVisitExpired,
    ApiErrorCode.invalidSale ||
    ApiErrorCode.validation => AppStrings.errorInvalidSale,
    ApiErrorCode.coinsOutOfRange => AppStrings.errorCoinsOutOfRange,
    ApiErrorCode.coinsNotInStep => AppStrings.errorCoinsNotInStep,
    ApiErrorCode.planUnavailable => AppStrings.errorPlanUnavailable,
    ApiErrorCode.limitPerSale => AppStrings.errorLimitPerSale,
    ApiErrorCode.limitDaily => AppStrings.errorLimitDaily,
    ApiErrorCode.idempotencyConflict => AppStrings.errorIdempotencyConflict,
    ApiErrorCode.sessionInvalid ||
    ApiErrorCode.sessionRevoked ||
    ApiErrorCode.sessionExpired => AppStrings.errorSessionExpired,
    ApiErrorCode.unknown => AppStrings.errorGeneric,
  };

  static AppFailure _fromDio(DioException e) {
    final inner = e.error;
    if (inner is SessionEndedException) return _sessionEnded(inner);

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return _timeout;
      case DioExceptionType.connectionError:
        return _network;
      case DioExceptionType.badResponse:
        return fromResponse(e.response?.statusCode, e.response?.data);
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
        return const AppFailure(
          kind: FailureKind.unexpected,
          message: AppStrings.errorGeneric,
        );
      case DioExceptionType.unknown:
        if (inner is SocketException || inner is HttpException) {
          return _network;
        }
        if (inner is TimeoutException) return _timeout;
        return const AppFailure(
          kind: FailureKind.unexpected,
          message: AppStrings.errorGeneric,
        );
    }
  }

  static AppFailure _sessionEnded(SessionEndedException e) => AppFailure(
    kind: FailureKind.sessionExpired,
    code: e.reason == SignOutReason.suspended
        ? ApiErrorCode.accountSuspended
        : ApiErrorCode.unknown,
    message:
        e.message ??
        (e.reason == SignOutReason.suspended
            ? AppStrings.errorAccountSuspended
            : AppStrings.errorSessionExpired),
  );

  // ── Logging ────────────────────────────────────────────────────────────

  /// One entry per failure: what the app decided. The request and response
  /// bodies are in the `ApiLogInterceptor` lines just above it. E.g.:
  ///
  /// ```text
  /// [Failure][submitSale] POST /api/v1/scanner/visits/v-1/sales → 409 (badResponse)
  ///   → api LIMIT_DAILY · transient: false · endsSession: false
  ///   shown: "Limite atteinte"
  /// ```
  static void _log(
    Object error,
    AppFailure failure, {
    StackTrace? stackTrace,
    String? operation,
  }) {
    final tag = operation == null ? '[Failure]' : '[Failure][$operation]';
    final lines = <String>[];

    if (error is DioException) {
      final request = error.requestOptions;
      final uri = request.uri;
      final target = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
      final status = error.response?.statusCode ?? 'no answer';
      lines.add(
        '$tag ${request.method} $target → $status (${error.type.name})',
      );

      final cause = error.error;
      if (cause is SessionEndedException) {
        lines.add('  session ended: ${cause.reason.name}');
      } else if (cause != null) {
        lines.add('  cause: ${cause.runtimeType}: $cause');
      }
    } else {
      lines.add('$tag ${error.runtimeType}: $error');
    }

    final code = failure.code == ApiErrorCode.unknown
        ? ''
        : ' ${failure.code.wire}';
    lines
      ..add(
        '  → ${failure.kind.name}$code'
        ' · transient: ${failure.isTransient}'
        ' · endsSession: ${failure.endsSession}',
      )
      ..add('  shown: "${failure.message}"');

    final text = lines.join('\n');
    switch (failure.kind) {
      // Something is wrong on the server or in the app: keep the trace.
      case FailureKind.server:
      case FailureKind.unexpected:
        AppLogger.e(
          text,
          error: error is DioException ? null : error,
          stackTrace: stackTrace,
        );
      // An answer the app expects (a refusal, no network, a closed session).
      case FailureKind.api:
      case FailureKind.network:
      case FailureKind.timeout:
      case FailureKind.sessionExpired:
        AppLogger.w(text);
    }
  }

  static const _network = AppFailure(
    kind: FailureKind.network,
    message: AppStrings.errorOffline,
  );

  static const _timeout = AppFailure(
    kind: FailureKind.timeout,
    message: AppStrings.errorTimeout,
  );
}
