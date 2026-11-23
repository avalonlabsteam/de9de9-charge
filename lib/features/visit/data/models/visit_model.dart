import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/offers.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/professional.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';

/// `POST /visits` answer.
abstract final class VisitModel {
  /// The validity the guide promises, if the answer's dates are unusable.
  static const _defaultValidity = Duration(minutes: 30);

  /// [receivedAt]: the phone's time when the answer arrived (see
  /// [Visit.deadline]).
  static Visit fromJson(
    Map<String, dynamic> json, {
    required DateTime receivedAt,
  }) {
    final visitId = json.stringOrNull('visitId');
    final pro = json.object('professional');
    if (visitId == null || pro == null) {
      throw const FormatException(
        'Visit answer without visitId or professional',
      );
    }
    final scannedAt = json.instant('scannedAt') ?? receivedAt.toUtc();
    final expiresAt =
        json.instant('expiresAt') ?? scannedAt.add(_defaultValidity);
    var validity = expiresAt.difference(scannedAt);
    if (validity.isNegative || validity > const Duration(hours: 2)) {
      validity = _defaultValidity;
    }
    final range = json.object('coinRange');

    return Visit(
      visitId: visitId,
      scannedAt: scannedAt,
      expiresAt: expiresAt,
      deadline: receivedAt.add(validity),
      professional: _professional(pro),
      coinRange: range == null ? null : coinRangeFromJson(range),
      plans: json.objects('plans').map(_plan).toList(growable: false),
    );
  }

  static CoinRange coinRangeFromJson(Map<String, dynamic> json) => CoinRange(
    minCoins: json.integer('minCoins'),
    maxCoins: json.integer('maxCoins'),
    maxCoinsForYou: json.integer('maxCoinsForYou'),
    stepCoins: json.integer('stepCoins', fallback: 1),
    coinPriceDzd: json.integer('coinPriceDzd'),
    commissionRatePercent: json.numberOrNull('commissionRatePercent') ?? 0,
  );

  static Map<String, dynamic> coinRangeToJson(CoinRange range) => {
    'minCoins': range.minCoins,
    'maxCoins': range.maxCoins,
    'maxCoinsForYou': range.maxCoinsForYou,
    'stepCoins': range.stepCoins,
    'coinPriceDzd': range.coinPriceDzd,
    'commissionRatePercent': range.commissionRatePercent,
  };

  static Professional _professional(Map<String, dynamic> json) {
    final sub = json.object('subscription');
    return Professional(
      id: json.string('id'),
      displayName: json.string('displayName'),
      photoUrl: json.stringOrNull('photoUrl'),
      wilaya: json.stringOrNull('wilaya'),
      subscription: sub == null
          ? null
          : CurrentSubscription(
              subscriptionTypeId: sub.integer('subscriptionTypeId'),
              name: sub.string('name'),
              expiresOn: sub.dateOnly('expiresOn'),
              isActive: sub.boolean('isActive'),
            ),
    );
  }

  static Plan _plan(Map<String, dynamic> json) => Plan(
    id: json.integer('id'),
    name: json.string('name'),
    durationInMonths: json.integer('durationInMonths'),
    priceDzd: json.integer('priceDzd'),
    commissionDzd: json.integer('commissionDzd'),
    expiresOnIfSold: json.dateOnly('expiresOnIfSold'),
  );
}
