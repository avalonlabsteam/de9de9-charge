import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/domain/repositories/visit_repository.dart';

class StartVisitUseCase {
  const StartVisitUseCase(this._repository);
  final VisitRepository _repository;

  Future<Result<Visit>> call({required String qr, GeoPoint? position}) =>
      _repository.startVisit(qr: qr, position: position);
}
