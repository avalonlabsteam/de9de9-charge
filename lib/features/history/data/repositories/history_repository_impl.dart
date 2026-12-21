import 'package:de9de9_charge/core/error/guard.dart';
import 'package:de9de9_charge/core/error/result.dart';
import 'package:de9de9_charge/features/history/data/datasources/history_remote_data_source.dart';
import 'package:de9de9_charge/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_charge/features/history/domain/repositories/history_repository.dart';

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
