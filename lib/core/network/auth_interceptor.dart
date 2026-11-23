import 'dart:io';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/network/token_refresher.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// Signs every call and keeps the session honest:
///
///  * attaches `Authorization: Bearer <access token>`, refreshing it first
///    when it expires within [TokenRefresher.refreshMargin];
///  * on a **401 without a session code** (JWT middleware: token expired),
///    refreshes once and replays the request (same body, so a sale keeps its
///    idempotency key);
///  * signs out only on the server's word: `401 SESSION_INVALID` /
///    `SESSION_REVOKED` / `SESSION_EXPIRED`, `403 ACCOUNT_SUSPENDED` (checked
///    on every call), a refused refresh, or a replay refused again. A network
///    failure never signs out.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._session,
    required this._refresher,
  });

  final Dio _dio;
  final AuthSession _session;
  final TokenRefresher _refresher;

  static const _replayedKey = 'auth.replayed';
  static const _sentTokenKey = 'auth.sentToken';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final stored = await _session.readTokens();
    if (stored == null) {
      const ended = SessionEndedException(SignOutReason.sessionExpired);
      await _session.close(ended.reason);
      return handler.reject(
        DioException(requestOptions: options, error: ended),
      );
    }
    var tokens = stored;
    // Refresh ahead of time, so the call doesn't leave with a dying token
    // (after a night away, the first call of the morning).
    if (tokens.expiresWithin(TokenRefresher.refreshMargin)) {
      try {
        tokens = await _refresher.refresh();
      } on SessionEndedException catch (ended) {
        await _session.close(ended.reason, message: ended.message);
        return handler.reject(
          DioException(requestOptions: options, error: ended),
        );
      } on DioException {
        // No network: go with the current token. If the server refuses it,
        // onError refreshes again.
      }
    }
    options.headers[HttpHeaders.authorizationHeader] =
        'Bearer ${tokens.accessToken}';
    options.extra[_sentTokenKey] = tokens.accessToken;
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    if (status != HttpStatus.unauthorized && status != HttpStatus.forbidden) {
      return handler.next(err);
    }
    final envelope = FailureMapper.readEnvelope(err.response?.data);

    if (status == HttpStatus.forbidden) {
      if (envelope.code == ApiErrorCode.accountSuspended) {
        AppLogger.w('[Auth] account suspended: signing out');
        await _session.close(
          SignOutReason.suspended,
          message: envelope.message,
        );
      }
      return handler.next(err);
    }

    // 401.
    final options = err.requestOptions;
    if (envelope.code.endsSession ||
        envelope.code == ApiErrorCode.invalidCredentials) {
      AppLogger.w('[Auth] session ended (${envelope.code.wire}): signing out');
      await _session.close(
        SignOutReason.sessionExpired,
        message: envelope.message,
      );
      return handler.next(err);
    }
    if (options.extra[_replayedKey] == true) {
      AppLogger.w('[Auth] refused again after a refresh: signing out');
      await _session.close(SignOutReason.sessionExpired);
      return handler.next(err);
    }

    try {
      // Another request may have refreshed while this one was in flight.
      final current = await _session.readTokens();
      if (current == null ||
          current.accessToken == options.extra[_sentTokenKey]) {
        await _refresher.refresh();
      }
      options.extra[_replayedKey] = true;
      // A multipart body (the profile photo) can be sent only once.
      if (options.data case final FormData form) options.data = form.clone();
      // Back through the whole chain: `onRequest` signs it with the new token.
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on SessionEndedException catch (ended) {
      await _session.close(ended.reason, message: ended.message);
      handler.next(
        DioException(
          requestOptions: options,
          response: err.response,
          type: DioExceptionType.badResponse,
          error: ended,
        ),
      );
    } on DioException catch (e) {
      // The refresh could not reach the server, or the replay failed on its
      // own (already handled by its own pass through this interceptor).
      handler.next(e);
    }
  }
}
