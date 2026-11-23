import 'dart:math' as math;

import 'package:de9de9_scanner/features/visit/domain/entities/commission.dart';
import 'package:equatable/equatable.dart';

/// How many coins the agent may sell on this visit, and at what price. The
/// agent picks the quantity; the app never sends a price.
class CoinRange extends Equatable {
  const CoinRange({
    required this.minCoins,
    required this.maxCoins,
    required this.maxCoinsForYou,
    required this.stepCoins,
    required this.coinPriceDzd,
    required this.commissionRatePercent,
  });

  final int minCoins;

  /// The admin's ceiling.
  final int maxCoins;

  /// [maxCoins] lowered by this agent's limits (per sale, what is left of
  /// the day's cash).
  final int maxCoinsForYou;
  final int stepCoins;
  final int coinPriceDzd;
  final num commissionRatePercent;

  int get _step => stepCoins > 0 ? stepCoins : 1;

  /// The smallest quantity that can be sold: [minCoins], on the step.
  int get lowest => (minCoins + _step - 1) ~/ _step * _step;

  /// The largest quantity this agent can sell now, on the step.
  int get highest => math.min(maxCoins, maxCoinsForYou) ~/ _step * _step;

  /// False when the agent's limits leave nothing to sell ("Limite atteinte").
  bool get canSell => highest >= lowest && lowest > 0;

  /// [coins] moved onto the step and into [lowest]..[highest].
  int snap(int coins) {
    if (!canSell) return lowest;
    final onStep = (coins / _step).round() * _step;
    return onStep.clamp(lowest, highest);
  }

  int priceFor(int coins) => coins * coinPriceDzd;

  int commissionFor(int coins) =>
      Commission.of(priceFor(coins), commissionRatePercent);

  @override
  List<Object?> get props => [
    minCoins,
    maxCoins,
    maxCoinsForYou,
    stepCoins,
    coinPriceDzd,
    commissionRatePercent,
  ];
}

/// A subscription plan the agent may sell to this pro.
class Plan extends Equatable {
  const Plan({
    required this.id,
    required this.name,
    required this.durationInMonths,
    required this.priceDzd,
    required this.commissionDzd,
    this.expiresOnIfSold,
  });

  final int id;
  final String name;
  final int durationInMonths;
  final int priceDzd;

  /// What the agent earns selling it, at their current rate.
  final int commissionDzd;

  /// The pro's expiry date if this plan is sold now (a running paid plan is
  /// extended from its expiry; a free one is replaced from today). A calendar
  /// date. Null once it is no longer known (another plan was sold on this
  /// visit: the receipt has the real date).
  final DateTime? expiresOnIfSold;

  Plan withoutProjectedExpiry() => Plan(
    id: id,
    name: name,
    durationInMonths: durationInMonths,
    priceDzd: priceDzd,
    commissionDzd: commissionDzd,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    durationInMonths,
    priceDzd,
    commissionDzd,
    expiresOnIfSold,
  ];
}
