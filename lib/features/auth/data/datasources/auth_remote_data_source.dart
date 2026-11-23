import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/features/auth/data/models/login_response_model.dart';
import 'package:dio/dio.dart';

abstract interface class AuthRemoteDataSource {
  /// Throws a [DioException] when refused (`INVALID_CREDENTIALS`,
  /// `LOCKED_OUT`, `ACCOUNT_SUSPENDED`).
  Future<LoginResponseModel> login({
    required String login,
    required String password,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  /// The public [Dio]: a failed login must not trigger the session's
  /// sign-out logic.
  const AuthRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<LoginResponseModel> login({
    required String login,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ScannerApi.login,
      data: {'login': login, 'password': password},
    );
    return LoginResponseModel.fromJson(response.data ?? const {});
  }
}
