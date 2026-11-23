import 'dart:async';

import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:de9de9_scanner/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';
import 'package:de9de9_scanner/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this._remote, required this._session});

  final AuthRemoteDataSource _remote;
  final AuthSession _session;

  @override
  Future<Result<Agent>> login({
    required String login,
    required String password,
  }) => guard('login', () async {
    final response = await _remote.login(login: login, password: password);
    await _session.open(response.tokens);
    return response.agent;
  });

  @override
  Future<void> restoreSession() => _session.restore();

  /// Signs out on the phone at once, then tells the server in the background
  /// (best effort: with no network the session simply ends unused).
  @override
  Future<void> logout() async {
    final tokens = await _session.readTokens();
    await _session.close(SignOutReason.userRequested);
    if (tokens == null) return;
    unawaited(_endOnServer(tokens.refreshToken));
  }

  Future<void> _endOnServer(String refreshToken) async {
    try {
      await _remote.logout(refreshToken: refreshToken);
    } on Object catch (e) {
      AppLogger.w('[Auth] server sign-out failed: ${e.runtimeType}');
    }
  }
}
