import 'dart:io';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:dio/dio.dart';

/// `POST /auth/refresh`, one at a time: requests that need it together all
/// wait for the same refresh.
///
/// Only the server's explicit refusal ends the session. A network failure
/// keeps the tokens and is tried again (a refresh never changes the refresh
/// token, so trying again is safe).
class TokenRefresher {
  TokenRefresher({
    required this._dio,
    required this._session,
    required this._install,
    this.retryDelays = const [Duration(seconds: 1), Duration(seconds: 3)],
  });

  /// A [Dio] without the auth interceptor (it would call itself).
  final Dio _dio;
  final AuthSession _session;
  final AppInstall _install;

  /// Waits before each new try after a quick failure (no network, a 5xx).
  final List<Duration> retryDelays;

  /// Requests refresh first when the access token expires within this.
  static const refreshMargin = Duration(minutes: 2);

  Future<SessionTokens>? _inFlight;

  /// The new tokens. Throws [SessionEndedException] when the server refuses
  /// (the session is over), or the [DioException] of a transport failure
  /// (the session goes on; the call can be tried again).
  Future<SessionTokens> refresh() =>
      _inFlight ??= _refresh().whenComplete(() => _inFlight = null);

  Future<SessionTokens> _refresh() async {
    final current = await _session.readTokens();
    if (current == null) {
      throw const SessionEndedException(SignOutReason.sessionExpired);
    }
    for (var attempt = 0; ; attempt++) {
      try {
        return await _post(current);
      } on DioException catch (e) {
        final ended = _endedBy(e);
        if (ended != null) {
          AppLogger.w('[Refresh] refused: ${_describe(e)}: signing out');
          throw ended;
        }
        if (!_worthRetrying(e) || attempt >= retryDelays.length) {
          AppLogger.w('[Refresh] failed: ${_describe(e)}: session kept');
          rethrow;
        }
        AppLogger.w(
          '[Refresh] ${_describe(e)}: retry ${attempt + 1}/${retryDelays.length}',
        );
        await Future<void>.delayed(retryDelays[attempt]);
      }
    }
  }

  Future<SessionTokens> _post(SessionTokens current) async {
    final sentAt = DateTime.now();
    final response = await _dio.post<Map<String, dynamic>>(
      ScannerApi.refresh,
      data: {
        'refreshToken': current.refreshToken,
        ..._install.toJson(),
        // Needed only by a session opened by an older build: the server then
        // moves it to this phone's own (and answers a new refresh token).
        'accessToken': current.accessToken,
      },
    );
    final data = response.data ?? const <String, dynamic>{};
    final token = data['token'];
    final refreshToken = data['refreshToken'];
    if (token is! String || refreshToken is! String) {
      throw const FormatException('Refresh answer without tokens');
    }
    final expiry = data['accessTokenExpiry'];
    final next = SessionTokens(
      accessToken: token,
      refreshToken: refreshToken,
      agentId: current.agentId,
      // An older server hands a still-valid token back unchanged, without its
      // expiry: unknown then, and its 401 will trigger the next refresh.
      accessTokenExpiry: token == current.accessToken
          ? null
          : SessionTokens.localExpiryOf(token, receivedAt: sentAt) ??
                (expiry is String ? DateTime.tryParse(expiry) : null),
    );
    await _session.updateTokens(next);
    return next;
  }

  /// The server's word that the session is over.
  static SessionEndedException? _endedBy(DioException e) {
    final status = e.response?.statusCode;
    if (status != HttpStatus.unauthorized && status != HttpStatus.forbidden) {
      return null;
    }
    final envelope = FailureMapper.readEnvelope(e.response?.data);
    final code = envelope.code;
    if (code == ApiErrorCode.accountSuspended) {
      return SessionEndedException(
        SignOutReason.suspended,
        message: envelope.message,
      );
    }
    // INVALID_CREDENTIALS: an older server's refusal.
    if (code.endsSession || code == ApiErrorCode.invalidCredentials) {
      return SessionEndedException(
        SignOutReason.sessionExpired,
        message: envelope.message,
      );
    }
    return null;
  }

  /// Quick failures that may pass: no network, the server or its proxy
  /// briefly down. A timeout is not tried again here (it already took long).
  static bool _worthRetrying(DioException e) => switch (e.type) {
    DioExceptionType.connectionError => true,
    DioExceptionType.unknown => e.error is SocketException,
    DioExceptionType.badResponse => (e.response?.statusCode ?? 0) >= 500,
    _ => false,
  };

  static String _describe(DioException e) {
    final status = e.response?.statusCode;
    if (status == null) return e.type.name;
    final code = FailureMapper.readEnvelope(e.response?.data).code;
    return code == ApiErrorCode.unknown ? '$status' : '$status ${code.wire}';
  }
}
