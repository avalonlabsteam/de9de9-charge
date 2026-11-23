import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/features/sale/data/models/sale_models.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/visit/data/models/visit_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fakes.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('VisitModel', () {
    final json = {
      'visitId': 'v-1',
      'scannedAt': '2026-11-18T14:02:11Z',
      'expiresAt': '2026-11-18T14:32:11Z',
      'professional': {
        'id': 'pro-1',
        'displayName': 'Yacine H.',
        'photoUrl': 'https://example.test/p.jpg',
        'wilaya': 'Alger',
        'subscription': {
          'subscriptionTypeId': 2,
          'name': 'Pro mensuel',
          'expiresOn': '2026-12-18',
          'isActive': true,
        },
      },
      'coinRange': {
        'minCoins': 100,
        'maxCoins': 5000,
        'maxCoinsForYou': 2000,
        'stepCoins': 10,
        'coinPriceDzd': 10,
        'commissionRatePercent': 10,
      },
      'plans': [
        {
          'id': 3,
          'name': 'Pro annuel',
          'durationInMonths': 12,
          'priceDzd': 12000,
          'commissionDzd': 1200,
          'expiresOnIfSold': '2027-12-18',
        },
      ],
    };

    test('counts the 30 minutes from arrival, not from the phone clock', () {
      final arrival = DateTime(2026, 11, 18, 9);

      final visit = VisitModel.fromJson(json, receivedAt: arrival);

      expect(visit.deadline, arrival.add(const Duration(minutes: 30)));
      expect(
        visit.isExpiredAt(arrival.add(const Duration(minutes: 29))),
        isFalse,
      );
      expect(
        visit.isExpiredAt(arrival.add(const Duration(minutes: 30))),
        isTrue,
      );
    });

    test('reads the minimal pro, the coin range and the plans', () {
      final visit = VisitModel.fromJson(json, receivedAt: DateTime(2026));

      expect(visit.professional.displayName, 'Yacine H.');
      expect(visit.professional.wilaya, 'Alger');
      expect(
        visit.professional.subscription?.expiresOn,
        DateTime(2026, 12, 18),
      );
      expect(visit.coinRange, sampleRange);
      expect(visit.plans.single.commissionDzd, 1200);
      expect(visit.plans.single.expiresOnIfSold, DateTime(2027, 12, 18));
    });

    test('a visit without coinRange offers no coins', () {
      final visit = VisitModel.fromJson(
        {...json}..remove('coinRange'),
        receivedAt: DateTime(2026),
      );
      expect(visit.coinRange, isNull);
      expect(visit.hasOffers, isTrue);
    });
  });

  group('CoinRange', () {
    test('snaps onto the step and into the agent range', () {
      expect(sampleRange.lowest, 100);
      expect(sampleRange.highest, 2000, reason: 'maxCoinsForYou, not 5000');
      expect(sampleRange.snap(354), 350);
      expect(sampleRange.snap(355), 360);
      expect(sampleRange.snap(20), 100);
      expect(sampleRange.snap(9999), 2000);
    });

    test('a ceiling below the minimum means "Limite atteinte"', () {
      const range = CoinRangeFixture.limited;
      expect(range.canSell, isFalse);
    });

    test('price and commission: rounded to the dinar, halves up', () {
      expect(sampleRange.priceFor(350), 3500);
      expect(sampleRange.commissionFor(350), 350);
      final item = CoinsItem(coins: 350, range: sampleRange);
      expect(item.toHandOverDzd, 3150);

      const odd = CoinRangeFixture.sevenAndAHalf;
      // 3 500 × 7.5 % = 262.5 → 263.
      expect(odd.commissionFor(350), 263);
      // 3 300 × 7.5 % = 247.5 → 248.
      expect(odd.commissionFor(330), 248);
      // 3 310 × 7.5 % = 248.25 → 248.
      expect(odd.commissionFor(331), 248);
    });
  });

  group('Sale request', () {
    test('sends the number of coins and the key, never a price', () {
      final body = SaleRequestModel.toJson(sampleDraft(key: 'k-1', coins: 350));

      expect(body, {
        'kind': 1,
        'coins': 350,
        'subscriptionTypeId': null,
        'idempotencyKey': 'k-1',
      });
    });

    test('a plan sends its id and no coins', () {
      final draft = SaleDraft(
        visitId: 'v-1',
        visitDeadline: DateTime(2026),
        professionalId: 'pro-1',
        professionalDisplayName: 'Yacine H.',
        idempotencyKey: 'k-2',
        item: const PlanItem(
          planId: 3,
          name: 'Pro annuel',
          durationInMonths: 12,
          priceDzd: 12000,
          commissionDzd: 1200,
        ),
      );
      expect(SaleRequestModel.toJson(draft), {
        'kind': 2,
        'coins': null,
        'subscriptionTypeId': 3,
        'idempotencyKey': 'k-2',
      });
    });

    test('refuses to build a request without a key', () {
      expect(() => SaleRequestModel.toJson(sampleDraft()), throwsStateError);
    });
  });

  group('PendingSaleModel', () {
    test('round-trips a coins sale with its range', () {
      final draft = sampleDraft(key: 'k-1', coins: 350);
      expect(
        PendingSaleModel.tryFromJson(PendingSaleModel.toJson(draft)),
        draft,
      );
    });

    test('round-trips a plan sale', () {
      final draft = SaleDraft(
        visitId: 'v-1',
        visitDeadline: DateTime(2026, 11, 18, 14, 32),
        professionalId: 'pro-1',
        professionalDisplayName: 'Yacine H.',
        professionalPhotoUrl: 'https://example.test/p.jpg',
        idempotencyKey: 'k-2',
        item: PlanItem(
          planId: 3,
          name: 'Pro annuel',
          durationInMonths: 12,
          priceDzd: 12000,
          commissionDzd: 1200,
          expiresOnIfSold: DateTime(2027, 12, 18),
        ),
      );
      expect(
        PendingSaleModel.tryFromJson(PendingSaleModel.toJson(draft)),
        draft,
      );
    });

    test('drops a draft of the old (v1, packs) format', () {
      expect(PendingSaleModel.tryFromJson({'v': 1}), isNull);
    });
  });

  group('Formatters', () {
    test('money groups thousands and never wraps', () {
      expect(Formatters.money(1000), '1 000 DA');
      expect(Formatters.money(12000), '12 000 DA');
      expect(Formatters.money(500), '500 DA');
    });

    test('percent keeps decimals the French way', () {
      expect(Formatters.percent(10), '10 %');
      expect(Formatters.percent(7.5), '7,5 %');
    });

    test('countdown is mm:ss and never negative', () {
      expect(
        Formatters.countdown(const Duration(minutes: 28, seconds: 4)),
        '28:04',
      );
      expect(Formatters.countdown(const Duration(seconds: -3)), '00:00');
    });

    test('apiDate and apiMonth', () {
      expect(Formatters.apiDate(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
      expect(Formatters.apiMonth(DateTime(2026, 11, 18)), '2026-11');
    });
  });
}
