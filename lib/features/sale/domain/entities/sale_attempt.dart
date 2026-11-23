import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';

/// How a tap on "Confirmer et encaisser" ended.
sealed class SaleAttempt {
  const SaleAttempt();
}

/// Sold. Collect the cash.
final class SaleCompleted extends SaleAttempt {
  const SaleCompleted(this.receipt);
  final SaleReceipt receipt;
}

/// The server refused: **nothing was sold**. [draft] has no key any more, so
/// a new tap is a new sale.
final class SaleRefused extends SaleAttempt {
  const SaleRefused(this.failure, this.draft);
  final AppFailure failure;
  final SaleDraft draft;
}

/// No answer: the sale **may** have been applied. [draft] keeps its key and
/// stays pending; retrying replays it and never charges twice.
final class SaleUncertain extends SaleAttempt {
  const SaleUncertain(this.failure, this.draft);
  final AppFailure failure;
  final SaleDraft draft;
}
