import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/history/data/models/sale_record_model.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';

abstract final class MonthlyStatementModel {
  static MonthlyStatement fromJson(Map<String, dynamic> json) {
    final month = _month(json.stringOrNull('month'));
    final totals = json.object('totals') ?? const <String, dynamic>{};
    final from = json.instant('from') ?? DateTime(month.year, month.month);
    return MonthlyStatement(
      month: month,
      from: from,
      to: json.instant('to') ?? DateTime(month.year, month.month + 1),
      totals: StatementTotals(
        sales: totals.integer('sales'),
        amountDzd: totals.integer('amountDzd'),
        commissionDzd: totals.integer('commissionDzd'),
        toHandOverDzd: totals.integer('toHandOverDzd'),
        settledDzd: totals.integer('settledDzd'),
      ),
      cashHeldDzd: json.integer('cashHeldDzd'),
      sales: SaleRecordModel.listFromJson(json.objects('sales')),
      settlements: [
        for (final s in json.objects('settlements'))
          Settlement(
            id: s.string('id'),
            createdAt: s.instant('createdAt') ?? from,
            amountDzd: s.integer('amountDzd'),
            note: s.stringOrNull('note'),
          ),
      ],
    );
  }

  /// `2026-11` → 1 November 2026 (this month if unreadable).
  static DateTime _month(String? raw) {
    final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(raw ?? '');
    if (match == null) {
      final now = DateTime.now();
      return DateTime(now.year, now.month);
    }
    return DateTime(int.parse(match[1]!), int.parse(match[2]!));
  }
}
