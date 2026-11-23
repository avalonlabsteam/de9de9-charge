import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';
import 'package:de9de9_scanner/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);
  final AuthRepository _repository;

  Future<Result<Agent>> call({
    required String login,
    required String password,
  }) => _repository.login(login: login.trim(), password: password);
}
