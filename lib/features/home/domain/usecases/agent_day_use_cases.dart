import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_scanner/features/home/domain/repositories/agent_repository.dart';

class GetAgentDayUseCase {
  const GetAgentDayUseCase(this._repository);
  final AgentRepository _repository;

  Future<Result<AgentDay>> call() => _repository.getAgentDay();
}

class GetTodaySummaryUseCase {
  const GetTodaySummaryUseCase(this._repository);
  final AgentRepository _repository;

  Future<Result<DaySummary>> call() => _repository.getTodaySummary();
}
