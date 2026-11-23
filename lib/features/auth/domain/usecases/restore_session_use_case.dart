import 'package:de9de9_scanner/features/auth/domain/repositories/auth_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.restoreSession();
}
