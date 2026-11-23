import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/repositories/sale_repository.dart';

/// The sale left without a receipt (app killed, network lost), if any.
class GetPendingSaleUseCase {
  const GetPendingSaleUseCase(this._repository);
  final SaleRepository _repository;

  Future<SaleDraft?> call() => _repository.pendingSale();
}

/// The pending sale each time it changes.
class WatchPendingSaleUseCase {
  const WatchPendingSaleUseCase(this._repository);
  final SaleRepository _repository;

  Stream<SaleDraft?> call() => _repository.pendingSaleChanges;
}

/// Confirmed sales as they arrive.
class WatchCompletedSalesUseCase {
  const WatchCompletedSalesUseCase(this._repository);
  final SaleRepository _repository;

  Stream<CompletedSale> call() => _repository.completedSales;
}
