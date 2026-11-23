import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';

abstract interface class HistoryRepository {
  /// Newest first. [from] / [to] are calendar days, both included.
  Future<Result<Paged<SaleRecord>>> getMySales({
    required int page,
    int pageSize = 20,
    DateTime? from,
    DateTime? to,
  });
}
