import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/features/auth/data/models/login_response_model.dart';
import 'package:dio/dio.dart';

abstract interface class AuthRemoteDataSource {
  /// Opens this phone's session. Throws a [DioException] when refused
  /// (`INVALID_CREDENTIALS`, `LOCKED_OUT`, `ACCOUNT_SUSPENDED`).
  Future<LoginResponseModel> login({
    required String login,
    required String password,
  });

  /// Ends this phone's session on the server (the agent's other phones stay
  /// signed in).
  Future<void> logout({required String refreshToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// The public [Dio]: a failed login must not trigger the session's
  /// sign-out logic.
  const AuthRemoteDataSourceImpl(this._dio, this._install);
  final Dio _dio;
  final AppInstall _install;

  @override
  Future<LoginResponseModel> login({
    required String login,
    required String password,
  }) async {
    final sentAt = DateTime.now();
    final response = await _dio.post<Map<String, dynamic>>(
      ScannerApi.login,
      data: {'login': login, 'password': password, ..._install.toJson()},
    );
    return LoginResponseModel.fromJson(
      response.data ?? const {},
      receivedAt: sentAt,
    );
  }

  @override
  Future<void> logout({required String refreshToken}) async {
    await _dio.post<dynamic>(
      ScannerApi.logout,
      data: {'refreshToken': refreshToken},
    );
  }
}
