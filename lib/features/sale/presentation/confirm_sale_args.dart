import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';

/// What the confirm screen is opened with.
class ConfirmSaleArgs {
  const ConfirmSaleArgs({required this.draft, this.fromVisit = false});

  final SaleDraft draft;

  /// Opened from the visit screen: "another sale for this pro" and "reload
  /// the visit" go back to it. False when resumed from home.
  final bool fromVisit;
}

/// What the confirm screen asks of the visit screen when it closes.
enum ConfirmSaleExit {
  /// The offer changed on the server (`COINS_OUT_OF_RANGE`,
  /// `COINS_NOT_IN_STEP`, `PLAN_UNAVAILABLE`): load the visit again.
  reloadVisit,
}
