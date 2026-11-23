import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:equatable/equatable.dart';

/// One past sale, as listed in the history and the monthly statement. The
/// pro is shown the minimal way: no phone number, no full name.
class SaleRecord extends Equatable {
  const SaleRecord({
    required this.id,
    required this.createdAt,
    required this.kind,
    required this.professionalDisplayName,
    required this.amountDzd,
    required this.commissionRatePercent,
    required this.commissionDzd,
    required this.toHandOverDzd,
    required this.paymentMethod,
    this.coins,
    this.planName,
    this.subscriptionExpiresAt,
  });

  final String id;
  final DateTime createdAt;
  final SaleKind kind;
  final String professionalDisplayName;
  final int? coins;
  final String? planName;
  final DateTime? subscriptionExpiresAt;
  final int amountDzd;
  final num commissionRatePercent;
  final int commissionDzd;
  final int toHandOverDzd;
  final String paymentMethod;

  @override
  List<Object?> get props => [
    id,
    createdAt,
    kind,
    professionalDisplayName,
    coins,
    planName,
    subscriptionExpiresAt,
    amountDzd,
    commissionRatePercent,
    commissionDzd,
    toHandOverDzd,
    paymentMethod,
  ];
}

/// A page of a list the server pages.
class Paged<T> extends Equatable {
  const Paged({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, page, pageSize, total];
}
