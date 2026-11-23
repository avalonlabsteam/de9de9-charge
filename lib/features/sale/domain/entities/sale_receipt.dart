import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:equatable/equatable.dart';

/// The server's receipt for a sale.
class SaleReceipt extends Equatable {
  const SaleReceipt({
    required this.saleId,
    required this.kind,
    required this.professionalDisplayName,
    required this.amountDzd,
    required this.commissionRatePercent,
    required this.commissionDzd,
    required this.toHandOverDzd,
    required this.paymentMethod,
    required this.commercialName,
    required this.commercialCode,
    required this.createdAt,
    required this.replayed,
    this.coins,
    this.subscriptionTypeId,
    this.planName,
    this.subscriptionExpiresAt,
  });

  final String saleId;
  final SaleKind kind;
  final String professionalDisplayName;

  /// Coins sale only.
  final int? coins;

  /// Plan sale only.
  final int? subscriptionTypeId;
  final String? planName;
  final DateTime? subscriptionExpiresAt;

  final int amountDzd;

  /// The agent's rate at the moment of the sale (kept even if it changes).
  final num commissionRatePercent;
  final int commissionDzd;
  final int toHandOverDzd;
  final String paymentMethod;
  final String commercialName;

  /// e.g. `COM-0007`, also on the pro's receipt.
  final String commercialCode;
  final DateTime createdAt;

  /// The same key was sent before: this is the first receipt, and nothing was
  /// charged again.
  final bool replayed;

  @override
  List<Object?> get props => [
    saleId,
    kind,
    professionalDisplayName,
    coins,
    subscriptionTypeId,
    planName,
    subscriptionExpiresAt,
    amountDzd,
    commissionRatePercent,
    commissionDzd,
    toHandOverDzd,
    paymentMethod,
    commercialName,
    commercialCode,
    createdAt,
    replayed,
  ];
}

/// A sale the server confirmed, with the draft it came from (the receipt
/// does not say which visit or pro it was for).
class CompletedSale extends Equatable {
  const CompletedSale({required this.draft, required this.receipt});

  final SaleDraft draft;
  final SaleReceipt receipt;

  @override
  List<Object?> get props => [draft, receipt];
}
