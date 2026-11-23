import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/auth/data/models/agent_model.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';

abstract final class DaySummaryModel {
  static DaySummary fromJson(Map<String, dynamic> json) => DaySummary(
    date: json.dateOnly('date') ?? DateTime.now(),
    visits: json.integer('visits'),
    sales: json.integer('sales'),
    amountDzd: json.integer('amountDzd'),
    commissionDzd: json.integer('commissionDzd'),
    monthSales: json.integer('monthSales'),
    monthAmountDzd: json.integer('monthAmountDzd'),
    monthCommissionDzd: json.integer('monthCommissionDzd'),
    cashHeldDzd: json.integer('cashHeldDzd'),
    commissionRatePercent: json.numberOrNull('commissionRatePercent') ?? 0,
    dailyCashLimitDzd: json.integerOrNull('dailyCashLimitDzd'),
    remainingTodayDzd: json.integerOrNull('remainingTodayDzd'),
  );
}

abstract final class AgentDayModel {
  static AgentDay fromJson(Map<String, dynamic> json) {
    final agent = json.object('agent');
    final today = json.object('today');
    if (agent == null || today == null) {
      throw const FormatException('/me answer without agent or today');
    }
    return AgentDay(
      agent: AgentModel.fromJson(agent),
      today: DaySummaryModel.fromJson(today),
    );
  }
}
