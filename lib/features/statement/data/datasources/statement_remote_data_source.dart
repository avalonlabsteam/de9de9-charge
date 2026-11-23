import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/features/statement/data/models/monthly_statement_model.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';
import 'package:dio/dio.dart';

abstract interface class StatementRemoteDataSource {
  Future<MonthlyStatement> getStatement({DateTime? month});
}

class StatementRemoteDataSourceImpl implements StatementRemoteDataSource {
  const StatementRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<MonthlyStatement> getStatement({DateTime? month}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ScannerApi.myStatement,
      // No month: the server picks the current one (Algiers calendar).
      queryParameters: {if (month != null) 'month': Formatters.apiMonth(month)},
    );
    return MonthlyStatementModel.fromJson(response.data ?? const {});
  }
}
