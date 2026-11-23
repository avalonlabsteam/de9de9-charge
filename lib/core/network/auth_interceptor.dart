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
///  * attaches `Authorization: Bearer <access token>`;
///  * on an **empty-body 401** (JWT middleware: token expired), refreshes once
///    and replays the request (same body, so a sale keeps its idempotency key);
///  * on a 401 with a body (`INVALID_CREDENTIALS`: the session is invalid), or
///    a refused refresh, signs out;
///  * on `403 ACCOUNT_SUSPENDED` (checked by the server on every call), signs
///    out with the server's message.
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
    final tokens = await _session.readTokens();
    if (tokens == null) {
      const ended = SessionEndedException(SignOutReason.sessionExpired);
      await _session.close(ended.reason);
      return handler.reject(
        DioException(requestOptions: options, error: ended),
      );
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
    final emptyBody =
        envelope.code == ApiErrorCode.unknown && envelope.message == null;
    if (!emptyBody || options.extra[_replayedKey] == true) {
      AppLogger.w('[Auth] session refused: signing out');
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
