import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_scanner/features/history/domain/repositories/history_repository.dart';

class GetMySalesUseCase {
  const GetMySalesUseCase(this._repository);
  final HistoryRepository _repository;

  static const pageSize = 20;

  Future<Result<Paged<SaleRecord>>> call({
    required int page,
    DateTime? from,
    DateTime? to,
  }) => _repository.getMySales(
    page: page,
    pageSize: pageSize,
    from: from,
    to: to,
  );
}
