import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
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

  @override
  Future<void> logout() => _session.close(SignOutReason.userRequested);
}
