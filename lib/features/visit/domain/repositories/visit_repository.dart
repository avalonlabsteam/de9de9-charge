import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';

abstract interface class VisitRepository {
  /// Opens a visit from the scanned text, sent **raw** (the server accepts
  /// the share link, `de9de9://pro/<id>` or a bare id).
  Future<Result<Visit>> startVisit({required String qr, GeoPoint? position});
}
