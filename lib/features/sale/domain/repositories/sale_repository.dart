import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';

abstract interface class SaleRepository {
  /// `POST /visits/{visitId}/sales`. [draft] must carry its idempotency key.
  Future<Result<SaleReceipt>> submit(SaleDraft draft);

  /// The signed-in agent's sale that has a key but no receipt yet.
  Future<SaleDraft?> pendingSale();
  Future<void> savePendingSale(SaleDraft draft);
  Future<void> clearPendingSale();

  /// The pending sale each time it is saved or cleared.
  Stream<SaleDraft?> get pendingSaleChanges;

  /// Every confirmed sale, as it arrives (home figures, the open visit).
  Stream<CompletedSale> get completedSales;
}
