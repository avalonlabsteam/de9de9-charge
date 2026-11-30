import 'package:de9de9_charge/core/error/result.dart';
import 'package:de9de9_charge/features/auth/domain/entities/agent.dart';
import 'package:de9de9_charge/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfilePhotoUseCase {
  const UpdateProfilePhotoUseCase(this._repository);
  final ProfileRepository _repository;

  Future<Result<Agent>> call(String filePath) =>
      _repository.updatePhoto(filePath);
}
