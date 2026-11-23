import 'package:bloc_test/bloc_test.dart';
import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/confirm_sale_use_case.dart';
import 'package:de9de9_scanner/features/sale/presentation/cubit/confirm_sale_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  int coinsOf(ConfirmSaleState state) => (state.draft.item as CoinsItem).coins;

  late FakeSaleRepository repository;
  ConfirmSaleCubit build({String? key}) => ConfirmSaleCubit(
    ConfirmSaleUseCase(
      repository,
      newKey: () => 'key-1',
      clock: () => DateTime(2026, 11, 18, 14),
    ),
    sampleDraft(deadline: DateTime(2026, 11, 18, 14, 30), key: key),
  );

  setUp(() {
    repository = FakeSaleRepository((_) => Success(sampleReceipt()));
  });

  blocTest<ConfirmSaleCubit, ConfirmSaleState>(
    'the stepper snaps the quantity onto the step and the range',
    build: build,
    act: (cubit) => cubit
      ..setCoins(354)
      ..setCoins(99999),
    verify: (cubit) => expect(coinsOf(cubit.state), 2000),
  );

  test('the quantity sent is the one on screen', () async {
    final cubit = build()..setCoins(350);
    await cubit.confirm();
    expect((repository.submitted.single.item as CoinsItem).coins, 350);
    await cubit.close();
  });

  test('once keyed (no answer), the quantity is locked', () async {
    repository.onSubmit = (_) => const Failure<SaleReceipt>(
      AppFailure(kind: FailureKind.timeout, message: 'timeout'),
    );
    final cubit = build()..setCoins(350);
    await cubit.confirm();
    expect(cubit.state.status, ConfirmSaleStatus.uncertain);
    expect(cubit.state.canEditQuantity, isFalse);

    cubit.setCoins(500);
    expect(coinsOf(cubit.state), 350, reason: 'a retry sends the same sale');
    await cubit.close();
  });

  test('a resumed (keyed) sale opens locked, as a retry', () async {
    final cubit = build(key: 'old-key');
    expect(cubit.state.status, ConfirmSaleStatus.uncertain);
    expect(cubit.state.canEditQuantity, isFalse);
    await cubit.close();
  });
}
