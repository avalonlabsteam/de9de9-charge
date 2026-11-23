import 'dart:io';

import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/failure_mapper.dart';
import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:dio/dio.dart';

/// `POST /auth/refresh`, one at a time: requests that hit a 401 together all
/// wait for the same refresh.
class TokenRefresher {
  TokenRefresher({required this._dio, required this._session});

  /// A [Dio] without the auth interceptor (it would call itself).
  final Dio _dio;
  final AuthSession _session;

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
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ScannerApi.refresh,
        data: {
          'accessToken': current.accessToken,
          'refreshToken': current.refreshToken,
        },
      );
      final data = response.data ?? const <String, dynamic>{};
      final token = data['token'];
      final refreshToken = data['refreshToken'];
      if (token is! String || refreshToken is! String) {
        throw const FormatException('Refresh answer without tokens');
      }
      // `accessTokenExpiry` is null when the access token was still valid
      // and came back unchanged.
      final expiry = data['accessTokenExpiry'];
      final next = current.copyWith(
        accessToken: token,
        refreshToken: refreshToken,
        accessTokenExpiry: expiry is String ? DateTime.tryParse(expiry) : null,
      );
      await _session.updateTokens(next);
      return next;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == HttpStatus.unauthorized || status == HttpStatus.forbidden) {
        final envelope = FailureMapper.readEnvelope(e.response?.data);
        final suspended = envelope.code == ApiErrorCode.accountSuspended;
        throw SessionEndedException(
          suspended ? SignOutReason.suspended : SignOutReason.sessionExpired,
          message: envelope.message,
        );
      }
      rethrow;
    }
  }
}
