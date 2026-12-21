import 'package:de9de9_charge/core/error/guard.dart';
import 'package:de9de9_charge/core/error/result.dart';
import 'package:de9de9_charge/features/auth/domain/entities/agent.dart';
import 'package:de9de9_charge/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:de9de9_charge/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);
  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<Agent>> updatePhoto(String filePath) =>
      guard('updatePhoto', () => _remote.updatePhoto(filePath));
}
