import 'dart:async';

import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/location/location_service.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/pending_sale_use_cases.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/professional.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:de9de9_scanner/features/visit/domain/usecases/start_visit_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class VisitState extends Equatable {
  const VisitState({required this.visit, this.reloading = false, this.failure});

  final Visit visit;
  final bool reloading;

  /// The last reload failed (the visit shown is the previous one).
  final AppFailure? failure;

  @override
  List<Object?> get props => [visit, reloading, failure];
}

/// The open visit. Several sales can be made on it while it is valid; it
/// applies each confirmed sale to what the screen shows, and loads the visit
/// again when the offer changed on the server.
class VisitCubit extends Cubit<VisitState> {
  VisitCubit(
    Visit visit, {
    required WatchCompletedSalesUseCase watchCompletedSales,
    required this._getPendingSale,
    required this._startVisit,
    required this._location,
  }) : super(VisitState(visit: visit)) {
    _subscription = watchCompletedSales().listen(_apply);
  }

  final GetPendingSaleUseCase _getPendingSale;
  final StartVisitUseCase _startVisit;
  final LocationService _location;
  late final StreamSubscription<CompletedSale> _subscription;

  /// A sale still waiting for its receipt must be finished first.
  Future<SaleDraft?> pendingSale() => _getPendingSale();

  /// Loads the visit again (the coin range or the plans changed). The server
  /// takes the pro's bare id as QR text.
  Future<void> reload() async {
    if (state.reloading) return;
    emit(VisitState(visit: state.visit, reloading: true));
    final result = await _startVisit(
      qr: state.visit.professional.id,
      position: _location.lastKnown,
    );
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(VisitState(visit: data));
      case Failure(:final failure):
        emit(VisitState(visit: state.visit, failure: failure));
    }
  }

  void _apply(CompletedSale sale) {
    final visit = state.visit;
    if (sale.draft.visitId != visit.visitId) return;
    final receipt = sale.receipt;
    if (receipt.kind != SaleKind.plan) return;

    final expiry = receipt.subscriptionExpiresAt?.toLocal();
    emit(
      VisitState(
        visit: visit.copyWith(
          professional: visit.professional.copyWith(
            subscription: CurrentSubscription(
              subscriptionTypeId: receipt.subscriptionTypeId ?? 0,
              name: receipt.planName ?? '',
              expiresOn: expiry == null
                  ? null
                  : DateTime(expiry.year, expiry.month, expiry.day),
              isActive: true,
            ),
          ),
          // The projected dates were computed before this sale: only the
          // server knows the next ones (they appear on the receipt).
          plans: [
            for (final plan in visit.plans) plan.withoutProjectedExpiry(),
          ],
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
