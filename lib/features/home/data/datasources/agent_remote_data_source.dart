import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/features/home/data/models/day_summary_model.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';
import 'package:dio/dio.dart';

abstract interface class AgentRemoteDataSource {
  Future<AgentDay> getAgentDay();
  Future<DaySummary> getTodaySummary();
}

class AgentRemoteDataSourceImpl implements AgentRemoteDataSource {
  const AgentRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<AgentDay> getAgentDay() async {
    final response = await _dio.get<Map<String, dynamic>>(ScannerApi.me);
    return AgentDayModel.fromJson(response.data ?? const {});
  }

  @override
  Future<DaySummary> getTodaySummary() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ScannerApi.todaySummary,
    );
    return DaySummaryModel.fromJson(response.data ?? const {});
  }
}
