import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';

abstract interface class AgentRepository {
  /// `GET /me`.
  Future<Result<AgentDay>> getAgentDay();

  /// `GET /me/summary`: only today's figures (after a sale).
  Future<Result<DaySummary>> getTodaySummary();
}
