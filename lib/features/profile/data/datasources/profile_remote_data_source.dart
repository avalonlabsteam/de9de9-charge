import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/features/auth/data/models/agent_model.dart';
import 'package:dio/dio.dart';

abstract interface class ProfileRemoteDataSource {
  /// `PUT /me/photo` (multipart, field `photo`). Answers the updated agent.
  Future<AgentModel> updatePhoto(String filePath);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  /// What the server accepts (jpg, jpeg, png, gif, webp, heic).
  static const _types = {
    'jpg': 'jpeg',
    'jpeg': 'jpeg',
    'png': 'png',
    'gif': 'gif',
    'webp': 'webp',
    'heic': 'heic',
  };

  @override
  Future<AgentModel> updatePhoto(String filePath) async {
    final name = filePath.split(RegExp(r'[/\\]')).last;
    final extension = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';
    final form = FormData.fromMap({
      'photo': await MultipartFile.fromFile(
        filePath,
        filename: name,
        contentType: DioMediaType('image', _types[extension] ?? 'jpeg'),
      ),
    });
    final response = await _dio.put<Map<String, dynamic>>(
      ScannerApi.myPhoto,
      data: form,
      options: Options(
        // An upload on a slow connection takes longer than a JSON call.
        sendTimeout: const Duration(minutes: 2),
      ),
    );
    final data = response.data ?? const {};
    // The updated agent, at the root or under `agent`.
    final agent = data['agent'];
    return AgentModel.fromJson(agent is Map<String, dynamic> ? agent : data);
  }
}
