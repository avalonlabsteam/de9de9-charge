import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/home/data/datasources/agent_remote_data_source.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_scanner/features/home/domain/repositories/agent_repository.dart';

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
