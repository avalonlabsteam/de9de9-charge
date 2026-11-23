import 'package:de9de9_scanner/core/error/api_error_code.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_attempt.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/confirm_sale_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 11, 18, 14, 10);
  final beforeDeadline = DateTime(2026, 11, 18, 14, 30);
  final afterDeadline = DateTime(2026, 11, 18, 14, 0);

  var keys = 0;
  late FakeSaleRepository repository;
  late ConfirmSaleUseCase confirm;

  const offline = AppFailure(kind: FailureKind.network, message: 'offline');

  setUp(() {
    keys = 0;
    repository = FakeSaleRepository((_) => Success(sampleReceipt()));
    confirm = ConfirmSaleUseCase(
      repository,
      newKey: () => 'key-${++keys}',
      clock: () => now,
    );
  });

  test(
    'creates the key on the first tap and saves it before sending',
    () async {
      final attempt = await confirm(sampleDraft(deadline: beforeDeadline));

      expect(attempt, isA<SaleCompleted>());
      expect(repository.submitted.single.idempotencyKey, 'key-1');
      // The key was on disk while the request was in flight…
      expect(repository.pendingAtSubmit.single?.idempotencyKey, 'key-1');
      // …and is dropped once the receipt is in.
      expect(repository.pending, isNull);
    },
  );

  test('without an answer, keeps the key and resends the same one', () async {
    repository.onSubmit = (_) => const Failure<SaleReceipt>(offline);

    final first = await confirm(sampleDraft(deadline: beforeDeadline));
    expect(first, isA<SaleUncertain>());
    final kept = (first as SaleUncertain).draft;
    expect(kept.idempotencyKey, 'key-1');
    expect(repository.pending?.idempotencyKey, 'key-1');

    repository.onSubmit = (_) => Success(sampleReceipt(replayed: true));
    final retry = await confirm(kept);

    expect(retry, isA<SaleCompleted>());
    expect((retry as SaleCompleted).receipt.replayed, isTrue);
    expect(repository.submitted.map((d) => d.idempotencyKey), [
      'key-1',
      'key-1',
    ]);
    expect(keys, 1, reason: 'a retry never creates a new key');
    expect(repository.pending, isNull);
  });

  test('a refusal proves nothing was sold: the key is dropped', () async {
    repository.onSubmit = (_) => const Failure<SaleReceipt>(
      AppFailure(
        kind: FailureKind.api,
        code: ApiErrorCode.limitDaily,
        message: 'Limite journalière atteinte',
        statusCode: 409,
      ),
    );

    final attempt = await confirm(sampleDraft(deadline: beforeDeadline));

    expect(attempt, isA<SaleRefused>());
    expect((attempt as SaleRefused).draft.idempotencyKey, isNull);
    expect(repository.pending, isNull);

    // The next tap is a new sale, with a new key.
    repository.onSubmit = (_) => Success(sampleReceipt());
    await confirm(attempt.draft);
    expect(repository.submitted.last.idempotencyKey, 'key-2');
  });

  test('keeps the key when the session ends mid-way', () async {
    repository.onSubmit = (_) => const Failure<SaleReceipt>(
      AppFailure(kind: FailureKind.sessionExpired, message: 'expired'),
    );

    final attempt = await confirm(sampleDraft(deadline: beforeDeadline));

    expect(attempt, isA<SaleUncertain>());
    expect(repository.pending?.idempotencyKey, 'key-1');
  });

  test('a first attempt on an expired visit is not sent', () async {
    final attempt = await confirm(sampleDraft(deadline: afterDeadline));

    expect(attempt, isA<SaleRefused>());
    expect((attempt as SaleRefused).failure.code, ApiErrorCode.visitExpired);
    expect(repository.submitted, isEmpty);
  });

  test('a retry is sent even after the visit expired', () async {
    final attempt = await confirm(
      sampleDraft(deadline: afterDeadline, key: 'key-old'),
    );

    expect(attempt, isA<SaleCompleted>());
    expect(repository.submitted.single.idempotencyKey, 'key-old');
  });
}
