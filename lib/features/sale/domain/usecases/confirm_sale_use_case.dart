import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_attempt.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/repositories/sale_repository.dart';
import 'package:uuid/uuid.dart';

/// Sends a sale exactly once, whatever the network does.
///
///  1. The idempotency key is created on the **first** tap and saved with the
///     draft **before** the request leaves, so it survives the app being
///     killed.
///  2. With an answer (receipt or refusal) the outcome is known and the
///     pending draft is dropped.
///  3. Without one (no network, timeout, 5xx, unreadable answer, session
///     ended mid-way) the draft and its key are kept: a retry sends the same
///     key and the server returns the first receipt (`replayed: true`).
class ConfirmSaleUseCase {
  ConfirmSaleUseCase(
    this._repository, {
    String Function()? newKey,
    DateTime Function()? clock,
  }) : _newKey = newKey ?? const Uuid().v4,
       _clock = clock ?? DateTime.now;

  final SaleRepository _repository;
  final String Function() _newKey;
  final DateTime Function() _clock;

  Future<SaleAttempt> call(SaleDraft draft) async {
    // A first attempt on an expired visit cannot succeed: don't send it. A
    // retry is always sent, since its first attempt may have gone through.
    if (!draft.isKeyed && draft.isVisitExpiredAt(_clock())) {
      return SaleRefused(
        const AppFailure(
          kind: FailureKind.api,
          code: ApiErrorCode.visitExpired,
          message: AppStrings.errorVisitExpired,
        ),
        draft,
      );
    }

    final keyed = draft.isKeyed ? draft : draft.withKey(_newKey());
    await _repository.savePendingSale(keyed);

    final result = await _repository.submit(keyed);
    switch (result) {
      case Success(:final data):
        await _repository.clearPendingSale();
        return SaleCompleted(data);
      case Failure(:final failure):
        if (_provesNothingWasSold(failure)) {
          await _repository.clearPendingSale();
          return SaleRefused(failure, keyed.withoutKey());
        }
        return SaleUncertain(failure, keyed);
    }
  }

  /// The server read the request and said no (a 4xx with its reason). A key
  /// it already knew would have returned the first receipt instead.
  static bool _provesNothingWasSold(AppFailure failure) =>
      failure.kind == FailureKind.api && !failure.endsSession;
}
