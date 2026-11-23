import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';
import 'package:de9de9_scanner/features/statement/domain/repositories/statement_repository.dart';

class GetMonthlyStatementUseCase {
  const GetMonthlyStatementUseCase(this._repository);
  final StatementRepository _repository;

  Future<Result<MonthlyStatement>> call({DateTime? month}) =>
      _repository.getStatement(month: month);
}
