import 'package:de9de9_scanner/features/visit/domain/entities/offers.dart';
import 'package:equatable/equatable.dart';

/// What a sale sells, as the API numbers it.
enum SaleKind {
  coins(1),
  plan(2);

  const SaleKind(this.wire);
  final int wire;

  static SaleKind? fromWire(int? value) {
    for (final kind in values) {
      if (kind.wire == value) return kind;
    }
    return null;
  }
}

/// The one thing being sold on the confirm screen.
sealed class SaleItem extends Equatable {
  const SaleItem();

  factory SaleItem.plan(Plan plan) => PlanItem(
    planId: plan.id,
    name: plan.name,
    durationInMonths: plan.durationInMonths,
    priceDzd: plan.priceDzd,
    commissionDzd: plan.commissionDzd,
    expiresOnIfSold: plan.expiresOnIfSold,
  );

  SaleKind get kind;

  /// The cash to collect. Shown only: the server prices the sale itself.
  int get priceDzd;

  /// What the agent keeps of [priceDzd].
  int get commissionDzd;

  /// What the agent hands over to the company.
  int get toHandOverDzd => priceDzd - commissionDzd;
}

/// A quantity of coins, chosen by the agent within [range].
final class CoinsItem extends SaleItem {
  const CoinsItem({required this.coins, required this.range});

  /// The smallest quantity of [range].
  factory CoinsItem.first(CoinRange range) =>
      CoinsItem(coins: range.lowest, range: range);

  final int coins;
  final CoinRange range;

  /// [value] snapped onto the range's step and bounds.
  CoinsItem withCoins(int value) =>
      CoinsItem(coins: range.snap(value), range: range);

  @override
  SaleKind get kind => SaleKind.coins;

  @override
  int get priceDzd => range.priceFor(coins);

  @override
  int get commissionDzd => range.commissionFor(coins);

  @override
  List<Object?> get props => [coins, range];
}

final class PlanItem extends SaleItem {
  const PlanItem({
    required this.planId,
    required this.name,
    required this.durationInMonths,
    required this.priceDzd,
    required this.commissionDzd,
    this.expiresOnIfSold,
  });

  final int planId;
  final String name;
  final int durationInMonths;
  @override
  final int priceDzd;
  @override
  final int commissionDzd;
  final DateTime? expiresOnIfSold;

  @override
  SaleKind get kind => SaleKind.plan;

  @override
  List<Object?> get props => [
    planId,
    name,
    durationInMonths,
    priceDzd,
    commissionDzd,
    expiresOnIfSold,
  ];
}
