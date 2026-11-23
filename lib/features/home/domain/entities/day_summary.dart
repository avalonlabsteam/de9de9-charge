import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';
import 'package:equatable/equatable.dart';

/// The agent's figures for today and this month (Algiers calendar).
class DaySummary extends Equatable {
  const DaySummary({
    required this.date,
    required this.visits,
    required this.sales,
    required this.amountDzd,
    required this.commissionDzd,
    required this.monthSales,
    required this.monthAmountDzd,
    required this.monthCommissionDzd,
    required this.cashHeldDzd,
    required this.commissionRatePercent,
    this.dailyCashLimitDzd,
    this.remainingTodayDzd,
  });

  final DateTime date;

  // Today.
  final int visits;
  final int sales;
  final int amountDzd;
  final int commissionDzd;

  // This month.
  final int monthSales;
  final int monthAmountDzd;
  final int monthCommissionDzd;

  /// "À remettre": everything collected, minus the agent's commission (which
  /// they keep), minus what they already handed over. All months.
  final int cashHeldDzd;
  final num commissionRatePercent;

  /// Null when there is no daily limit. The limit counts the cash collected,
  /// commission included.
  final int? dailyCashLimitDzd;
  final int? remainingTodayDzd;

  bool get hasDailyLimit => dailyCashLimitDzd != null && dailyCashLimitDzd! > 0;

  /// How much of today's limit is used, 0..1.
  double get dailyLimitUsage {
    if (!hasDailyLimit) return 0;
    final limit = dailyCashLimitDzd!;
    final used = limit - (remainingTodayDzd ?? limit);
    return (used / limit).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
    date,
    visits,
    sales,
    amountDzd,
    commissionDzd,
    monthSales,
    monthAmountDzd,
    monthCommissionDzd,
    cashHeldDzd,
    commissionRatePercent,
    dailyCashLimitDzd,
    remainingTodayDzd,
  ];
}

/// `GET /me`: the agent and their day.
class AgentDay extends Equatable {
  const AgentDay({required this.agent, required this.today});

  final Agent agent;
  final DaySummary today;

  @override
  List<Object?> get props => [agent, today];
}
