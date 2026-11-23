import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/features/sale/data/models/sale_models.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:dio/dio.dart';

abstract interface class SaleRemoteDataSource {
  Future<SaleReceipt> submit(SaleDraft draft);
}

class SaleRemoteDataSourceImpl implements SaleRemoteDataSource {
  const SaleRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<SaleReceipt> submit(SaleDraft draft) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ScannerApi.visitSales(draft.visitId),
      data: SaleRequestModel.toJson(draft),
    );
    return SaleReceiptModel.fromJson(response.data ?? const {});
  }
}
