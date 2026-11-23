import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';
import 'package:de9de9_scanner/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:de9de9_scanner/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<Agent>> updatePhoto(String filePath) =>
      guard('updatePhoto', () => _remote.updatePhoto(filePath));
}
