import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:equatable/equatable.dart';

/// The month's figures.
class StatementTotals extends Equatable {
  const StatementTotals({
    required this.sales,
    required this.amountDzd,
    required this.commissionDzd,
    required this.toHandOverDzd,
    required this.settledDzd,
  });

  final int sales;

  /// Cash collected.
  final int amountDzd;

  /// What the agent kept.
  final int commissionDzd;

  /// What the agent owed for the month's sales.
  final int toHandOverDzd;

  /// What the agent handed over during the month.
  final int settledDzd;

  @override
  List<Object?> get props => [
    sales,
    amountDzd,
    commissionDzd,
    toHandOverDzd,
    settledDzd,
  ];
}

/// A handover of cash to the company, recorded by an admin.
class Settlement extends Equatable {
  const Settlement({
    required this.id,
    required this.createdAt,
    required this.amountDzd,
    this.note,
  });

  final String id;
  final DateTime createdAt;
  final int amountDzd;
  final String? note;

  @override
  List<Object?> get props => [id, createdAt, amountDzd, note];
}

/// `GET /me/statement?month=yyyy-MM` (Algiers calendar).
class MonthlyStatement extends Equatable {
  const MonthlyStatement({
    required this.month,
    required this.from,
    required this.to,
    required this.totals,
    required this.cashHeldDzd,
    required this.sales,
    required this.settlements,
  });

  /// The first day of the month.
  final DateTime month;

  /// The month's bounds (UTC).
  final DateTime from;
  final DateTime to;

  /// The month only.
  final StatementTotals totals;

  /// What the agent owes **now**, across all months.
  final int cashHeldDzd;

  /// Oldest first.
  final List<SaleRecord> sales;
  final List<Settlement> settlements;

  @override
  List<Object?> get props => [
    month,
    from,
    to,
    totals,
    cashHeldDzd,
    sales,
    settlements,
  ];
}
