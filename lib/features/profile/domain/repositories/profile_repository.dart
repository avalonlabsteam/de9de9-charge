import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';

abstract interface class ProfileRepository {
  /// The agent's new photo (jpg, png, gif, webp or heic, up to 10 MB; the
  /// server resizes it). `VALIDATION` when the file is not an image.
  Future<Result<Agent>> updatePhoto(String filePath);
}
