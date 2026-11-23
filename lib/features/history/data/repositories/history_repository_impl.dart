import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/history/data/datasources/history_remote_data_source.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_scanner/features/history/domain/repositories/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  const HistoryRepositoryImpl(this._remote);
  final HistoryRemoteDataSource _remote;

  @override
  Future<Result<Paged<SaleRecord>>> getMySales({
    required int page,
    int pageSize = 20,
    DateTime? from,
    DateTime? to,
  }) => guard(
    'getMySales',
    () =>
        _remote.getMySales(page: page, pageSize: pageSize, from: from, to: to),
  );
}
