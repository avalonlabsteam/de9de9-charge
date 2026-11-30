import 'package:de9de9_charge/core/error/guard.dart';
import 'package:de9de9_charge/core/error/result.dart';
import 'package:de9de9_charge/features/home/data/datasources/agent_remote_data_source.dart';
import 'package:de9de9_charge/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_charge/features/home/domain/repositories/agent_repository.dart';

class AgentRepositoryImpl implements AgentRepository {
  const AgentRepositoryImpl(this._remote);
  final AgentRemoteDataSource _remote;

  @override
  Future<Result<AgentDay>> getAgentDay() =>
      guard('getAgentDay', _remote.getAgentDay);

  @override
  Future<Result<DaySummary>> getTodaySummary() =>
      guard('getTodaySummary', _remote.getTodaySummary);
}
