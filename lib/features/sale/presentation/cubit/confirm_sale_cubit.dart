import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_attempt.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/confirm_sale_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ConfirmSaleStatus {
  /// Waiting for the agent's tap.
  ready,
  submitting,

  /// No answer: retry sends the same key.
  uncertain,

  /// The server said no: nothing was sold.
  refused,
  completed,
}

final class ConfirmSaleState extends Equatable {
  const ConfirmSaleState({
    required this.draft,
    this.status = ConfirmSaleStatus.ready,
    this.failure,
    this.receipt,
  });

  final SaleDraft draft;
  final ConfirmSaleStatus status;
  final AppFailure? failure;
  final SaleReceipt? receipt;

  /// The sale may be on the server without a receipt here: leaving must be
  /// a conscious choice.
  bool get isUnresolved =>
      status == ConfirmSaleStatus.submitting ||
      status == ConfirmSaleStatus.uncertain;

  /// The quantity can change until the first tap on "Confirmer".
  bool get canEditQuantity =>
      !draft.isKeyed &&
      (status == ConfirmSaleStatus.ready ||
          status == ConfirmSaleStatus.refused);

  @override
  List<Object?> get props => [draft, status, failure, receipt];
}

class ConfirmSaleCubit extends Cubit<ConfirmSaleState> {
  ConfirmSaleCubit(this._confirmSale, SaleDraft draft)
    : super(
        ConfirmSaleState(
          draft: draft,
          // Resumed after a crash or a lost answer: it is a retry.
          status: draft.isKeyed
              ? ConfirmSaleStatus.uncertain
              : ConfirmSaleStatus.ready,
        ),
      );

  final ConfirmSaleUseCase _confirmSale;

  /// A new number of coins from the stepper, snapped onto the range. Ignored
  /// once the sale has its key: a retry must send exactly the same sale.
  void setCoins(int coins) {
    final item = state.draft.item;
    if (!state.canEditQuantity || item is! CoinsItem) return;
    final next = item.withCoins(coins);
    if (next == item && state.status == ConfirmSaleStatus.ready) return;
    emit(ConfirmSaleState(draft: state.draft.withItem(next)));
  }

  /// "Confirmer et encaisser" or "Réessayer la même vente".
  Future<void> confirm() async {
    if (state.status == ConfirmSaleStatus.submitting ||
        state.status == ConfirmSaleStatus.completed) {
      return;
    }
    // Taps while the request runs are ignored (see above). The use case
    // creates the key on the first attempt and keeps it on the draft it
    // hands back, so every later tap is a retry of this same sale.
    emit(
      ConfirmSaleState(
        draft: state.draft,
        status: ConfirmSaleStatus.submitting,
      ),
    );

    final attempt = await _confirmSale(state.draft);
    if (isClosed) return;
    emit(switch (attempt) {
      SaleCompleted(:final receipt) => ConfirmSaleState(
        draft: state.draft,
        status: ConfirmSaleStatus.completed,
        receipt: receipt,
      ),
      SaleRefused(:final failure, :final draft) => ConfirmSaleState(
        draft: draft,
        status: ConfirmSaleStatus.refused,
        failure: failure,
      ),
      SaleUncertain(:final failure, :final draft) => ConfirmSaleState(
        draft: draft,
        status: ConfirmSaleStatus.uncertain,
        failure: failure,
      ),
    });
  }
}
