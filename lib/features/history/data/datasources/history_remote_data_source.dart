import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/features/history/data/models/sale_record_model.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:dio/dio.dart';

abstract interface class HistoryRemoteDataSource {
  Future<Paged<SaleRecord>> getMySales({
    required int page,
    required int pageSize,
    DateTime? from,
    DateTime? to,
  });
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  const HistoryRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<Paged<SaleRecord>> getMySales({
    required int page,
    required int pageSize,
    DateTime? from,
    DateTime? to,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ScannerApi.mySales,
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        // Dates without a time: `to` then means "through that whole day".
        if (from != null) 'from': Formatters.apiDate(from),
        if (to != null) 'to': Formatters.apiDate(to),
      },
    );
    return SaleRecordModel.pageFromJson(response.data ?? const {});
  }
}
