import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/features/visit/data/datasources/visit_remote_data_source.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/domain/repositories/visit_repository.dart';

class VisitRepositoryImpl implements VisitRepository {
  const VisitRepositoryImpl(this._remote);
  final VisitRemoteDataSource _remote;

  @override
  Future<Result<Visit>> startVisit({required String qr, GeoPoint? position}) =>
      guard('startVisit', () => _remote.startVisit(qr: qr, position: position));
}
