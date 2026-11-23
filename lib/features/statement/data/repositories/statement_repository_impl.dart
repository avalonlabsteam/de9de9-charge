import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/statement/data/datasources/statement_remote_data_source.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';
import 'package:de9de9_scanner/features/statement/domain/repositories/statement_repository.dart';

class StatementRepositoryImpl implements StatementRepository {
  const StatementRepositoryImpl(this._remote);
  final StatementRemoteDataSource _remote;

  @override
  Future<Result<MonthlyStatement>> getStatement({DateTime? month}) =>
      guard('getStatement', () => _remote.getStatement(month: month));
}
