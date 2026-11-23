import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';

abstract interface class StatementRepository {
  /// The statement of [month] (its year and month count), or of the current
  /// month when null.
  Future<Result<MonthlyStatement>> getStatement({DateTime? month});
}
