import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';

abstract final class SaleRecordModel {
  static SaleRecord? tryFromJson(Map<String, dynamic> json) {
    final id = json.stringOrNull('id');
    final kind = SaleKind.fromWire(json.integerOrNull('kind'));
    final createdAt = json.instant('createdAt');
    if (id == null || kind == null || createdAt == null) return null;
    final amount = json.integer('amountDzd');
    final commission = json.integer('commissionDzd');
    return SaleRecord(
      id: id,
      createdAt: createdAt,
      kind: kind,
      professionalDisplayName: json.string('professionalDisplayName'),
      coins: json.integerOrNull('coins'),
      planName: json.stringOrNull('planName'),
      subscriptionExpiresAt: json.instant('subscriptionExpiresAt'),
      amountDzd: amount,
      commissionRatePercent: json.numberOrNull('commissionRatePercent') ?? 0,
      commissionDzd: commission,
      toHandOverDzd: json.integerOrNull('toHandOverDzd') ?? amount - commission,
      paymentMethod: json.string('paymentMethod'),
    );
  }

  /// The readable rows of [items] (a malformed row is skipped).
  static List<SaleRecord> listFromJson(List<Map<String, dynamic>> items) =>
      items.map(tryFromJson).whereType<SaleRecord>().toList(growable: false);

  static Paged<SaleRecord> pageFromJson(Map<String, dynamic> json) => Paged(
    items: listFromJson(json.objects('items')),
    page: json.integer('page', fallback: 1),
    pageSize: json.integer('pageSize', fallback: 20),
    total: json.integer('total'),
  );
}
