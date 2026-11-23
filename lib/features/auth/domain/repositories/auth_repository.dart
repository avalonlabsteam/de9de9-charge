import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';

abstract interface class AuthRepository {
  /// [login] is the agent's e-mail or phone number. Opens the session.
  Future<Result<Agent>> login({
    required String login,
    required String password,
  });

  /// Reads the stored session at launch.
  Future<void> restoreSession();

  /// Closes the session on this phone.
  Future<void> logout();
}
