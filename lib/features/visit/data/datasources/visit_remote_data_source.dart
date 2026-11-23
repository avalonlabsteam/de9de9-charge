import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/core/network/api_endpoints.dart';
import 'package:de9de9_scanner/features/visit/data/models/visit_model.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:dio/dio.dart';

abstract interface class VisitRemoteDataSource {
  Future<Visit> startVisit({required String qr, GeoPoint? position});
}

class VisitRemoteDataSourceImpl implements VisitRemoteDataSource {
  const VisitRemoteDataSourceImpl(this._dio, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _clock;

  @override
  Future<Visit> startVisit({required String qr, GeoPoint? position}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ScannerApi.visits,
      data: {
        'qr': qr,
        if (position != null) 'latitude': position.latitude,
        if (position != null) 'longitude': position.longitude,
      },
    );
    return VisitModel.fromJson(response.data ?? const {}, receivedAt: _clock());
  }
}
