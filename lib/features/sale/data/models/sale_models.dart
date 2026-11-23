import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/visit/data/models/visit_model.dart';

/// The body of `POST /visits/{visitId}/sales`: the number of coins or the
/// plan id, and the key. Never a price.
abstract final class SaleRequestModel {
  static Map<String, dynamic> toJson(SaleDraft draft) {
    final key = draft.idempotencyKey;
    if (key == null) throw StateError('A sale is never sent without its key');
    final item = draft.item;
    return {
      'kind': item.kind.wire,
      'coins': item is CoinsItem ? item.coins : null,
      'subscriptionTypeId': item is PlanItem ? item.planId : null,
      'idempotencyKey': key,
    };
  }
}

abstract final class SaleReceiptModel {
  static SaleReceipt fromJson(Map<String, dynamic> json) {
    final saleId = json.stringOrNull('saleId');
    final kind = SaleKind.fromWire(json.integerOrNull('kind'));
    if (saleId == null || kind == null) {
      throw const FormatException('Receipt without saleId or kind');
    }
    final amount = json.integer('amountDzd');
    final commission = json.integer('commissionDzd');
    return SaleReceipt(
      saleId: saleId,
      kind: kind,
      professionalDisplayName: json.string('professionalDisplayName'),
      coins: json.integerOrNull('coins'),
      subscriptionTypeId: json.integerOrNull('subscriptionTypeId'),
      planName: json.stringOrNull('planName'),
      subscriptionExpiresAt: json.instant('subscriptionExpiresAt'),
      amountDzd: amount,
      commissionRatePercent: json.numberOrNull('commissionRatePercent') ?? 0,
      commissionDzd: commission,
      toHandOverDzd: json.integerOrNull('toHandOverDzd') ?? amount - commission,
      paymentMethod: json.string('paymentMethod'),
      commercialName: json.string('commercialName'),
      commercialCode: json.string('commercialCode'),
      createdAt: json.instant('createdAt') ?? DateTime.now().toUtc(),
      replayed: json.boolean('replayed'),
    );
  }
}

/// A [SaleDraft] as kept on the phone between launches.
abstract final class PendingSaleModel {
  /// v2: coins chosen within a range (v1 sold fixed packs; such drafts are
  /// dropped, their request format no longer exists).
  static const _version = 2;

  static Map<String, dynamic> toJson(SaleDraft draft) {
    final item = draft.item;
    return {
      'v': _version,
      'visitId': draft.visitId,
      'visitDeadline': draft.visitDeadline.toIso8601String(),
      'professionalId': draft.professionalId,
      'professionalDisplayName': draft.professionalDisplayName,
      'professionalPhotoUrl': draft.professionalPhotoUrl,
      'idempotencyKey': draft.idempotencyKey,
      'item': switch (item) {
        CoinsItem() => {
          'kind': item.kind.wire,
          'coins': item.coins,
          'range': VisitModel.coinRangeToJson(item.range),
        },
        PlanItem() => {
          'kind': item.kind.wire,
          'planId': item.planId,
          'name': item.name,
          'durationInMonths': item.durationInMonths,
          'priceDzd': item.priceDzd,
          'commissionDzd': item.commissionDzd,
          'expiresOnIfSold': item.expiresOnIfSold?.toIso8601String(),
        },
      },
    };
  }

  /// Null for anything unreadable (an older format, a corrupt write).
  static SaleDraft? tryFromJson(Map<String, dynamic> json) {
    if (json.integerOrNull('v') != _version) return null;
    final itemJson = json.object('item');
    final deadline = json.instant('visitDeadline');
    final visitId = json.stringOrNull('visitId');
    if (itemJson == null || deadline == null || visitId == null) return null;

    final SaleItem item;
    switch (SaleKind.fromWire(itemJson.integerOrNull('kind'))) {
      case SaleKind.coins:
        final range = itemJson.object('range');
        if (range == null) return null;
        item = CoinsItem(
          coins: itemJson.integer('coins'),
          range: VisitModel.coinRangeFromJson(range),
        );
      case SaleKind.plan:
        item = PlanItem(
          planId: itemJson.integer('planId'),
          name: itemJson.string('name'),
          durationInMonths: itemJson.integer('durationInMonths'),
          priceDzd: itemJson.integer('priceDzd'),
          commissionDzd: itemJson.integer('commissionDzd'),
          expiresOnIfSold: itemJson.instant('expiresOnIfSold'),
        );
      case null:
        return null;
    }
    return SaleDraft(
      visitId: visitId,
      visitDeadline: deadline,
      professionalId: json.string('professionalId'),
      professionalDisplayName: json.string('professionalDisplayName'),
      professionalPhotoUrl: json.stringOrNull('professionalPhotoUrl'),
      idempotencyKey: json.stringOrNull('idempotencyKey'),
      item: item,
    );
  }
}
