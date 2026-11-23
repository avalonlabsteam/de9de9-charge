import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/session/token_storage.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/repositories/sale_repository.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/offers.dart';
import 'package:dio/dio.dart';

class InMemoryTokenStorage implements TokenStorage {
  SessionTokens? tokens;

  @override
  Future<SessionTokens?> read() async => tokens;

  @override
  Future<void> write(SessionTokens value) async => tokens = value;

  @override
  Future<void> clear() async => tokens = null;
}

/// Answers Dio requests from a function, and records them.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(int status, [Object? body]) => ResponseBody.fromString(
  body == null ? '' : jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

/// A sale repository that remembers what the use case did with it.
class FakeSaleRepository implements SaleRepository {
  FakeSaleRepository(this.onSubmit);

  Result<SaleReceipt> Function(SaleDraft draft) onSubmit;

  SaleDraft? pending;
  final submitted = <SaleDraft>[];

  /// What was pending at the moment each request left.
  final pendingAtSubmit = <SaleDraft?>[];

  @override
  Future<Result<SaleReceipt>> submit(SaleDraft draft) async {
    submitted.add(draft);
    pendingAtSubmit.add(pending);
    return onSubmit(draft);
  }

  @override
  Future<SaleDraft?> pendingSale() async => pending;

  @override
  Future<void> savePendingSale(SaleDraft draft) async => pending = draft;

  @override
  Future<void> clearPendingSale() async => pending = null;

  @override
  Stream<SaleDraft?> get pendingSaleChanges => const Stream.empty();

  @override
  Stream<CompletedSale> get completedSales => const Stream.empty();
}

/// 100 to 5 000 coins in steps of 10 (this agent: up to 2 000), 10 DA a coin,
/// 10 % commission.
const sampleRange = CoinRange(
  minCoins: 100,
  maxCoins: 5000,
  maxCoinsForYou: 2000,
  stepCoins: 10,
  coinPriceDzd: 10,
  commissionRatePercent: 10,
);

SaleDraft sampleDraft({DateTime? deadline, String? key, int coins = 100}) =>
    SaleDraft(
      visitId: 'visit-1',
      visitDeadline: deadline ?? DateTime(2026, 11, 18, 15),
      professionalId: 'pro-1',
      professionalDisplayName: 'Yacine H.',
      item: CoinsItem(coins: coins, range: sampleRange),
      idempotencyKey: key,
    );

SaleReceipt sampleReceipt({bool replayed = false}) => SaleReceipt(
  saleId: 'sale-1',
  kind: SaleKind.coins,
  professionalDisplayName: 'Yacine H.',
  coins: 100,
  amountDzd: 1000,
  commissionRatePercent: 10,
  commissionDzd: 100,
  toHandOverDzd: 900,
  paymentMethod: 'Cash',
  commercialName: 'Ahmed Benali',
  commercialCode: 'COM-0007',
  createdAt: DateTime.utc(2026, 11, 18, 14, 3, 40),
  replayed: replayed,
);

abstract final class CoinRangeFixture {
  /// The agent's limits leave less than the minimum.
  static const limited = CoinRange(
    minCoins: 100,
    maxCoins: 5000,
    maxCoinsForYou: 90,
    stepCoins: 10,
    coinPriceDzd: 10,
    commissionRatePercent: 10,
  );

  /// A decimal rate, to check the rounding.
  static const sevenAndAHalf = CoinRange(
    minCoins: 100,
    maxCoins: 5000,
    maxCoinsForYou: 5000,
    stepCoins: 1,
    coinPriceDzd: 10,
    commissionRatePercent: 7.5,
  );
}
