import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/domain/usecases/start_visit_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ScanStatus { scanning, resolving, failure, found }

final class ScanState extends Equatable {
  const ScanState({
    this.status = ScanStatus.scanning,
    this.qr,
    this.failure,
    this.visit,
  });

  final ScanStatus status;

  /// The last text read, kept to retry after a network failure.
  final String? qr;
  final AppFailure? failure;
  final Visit? visit;

  @override
  List<Object?> get props => [status, qr, failure, visit];
}

/// Reads one QR code at a time: detections are ignored until the current one
/// is answered.
class ScanCubit extends Cubit<ScanState> {
  ScanCubit({required this._startVisit, required this._location})
    : super(const ScanState());

  final StartVisitUseCase _startVisit;
  final LocationService _location;

  /// The raw text of a detected code. Sent as is: the server knows every
  /// form of a pro's QR code.
  Future<void> onDetected(String? raw) async {
    final qr = raw?.trim();
    if (state.status != ScanStatus.scanning || qr == null || qr.isEmpty) return;
    await _resolve(qr);
  }

  /// Same code again, after a network failure.
  Future<void> retry() async {
    final qr = state.qr;
    if (qr != null && state.status == ScanStatus.failure) await _resolve(qr);
  }

  void rescan() => emit(const ScanState());

  Future<void> _resolve(String qr) async {
    emit(ScanState(status: ScanStatus.resolving, qr: qr));
    // Whatever position is known right now: GPS never delays a scan.
    final result = await _startVisit(qr: qr, position: _location.lastKnown);
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(ScanState(status: ScanStatus.found, qr: qr, visit: data));
      case Failure(:final failure):
        emit(ScanState(status: ScanStatus.failure, qr: qr, failure: failure));
    }
  }
}
