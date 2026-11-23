import 'dart:async';

import 'package:de9de9_scanner/core/error/guard.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/core/session/auth_session.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:de9de9_scanner/features/sale/data/datasources/pending_sale_local_data_source.dart';
import 'package:de9de9_scanner/features/sale/data/datasources/sale_remote_data_source.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/domain/repositories/sale_repository.dart';

class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl({
    required this._remote,
    required this._local,
    required this._session,
  });

  final SaleRemoteDataSource _remote;
  final PendingSaleLocalDataSource _local;
  final AuthSession _session;

  final _completed = StreamController<CompletedSale>.broadcast();
  final _pending = StreamController<SaleDraft?>.broadcast();

  @override
  Stream<CompletedSale> get completedSales => _completed.stream;

  @override
  Stream<SaleDraft?> get pendingSaleChanges => _pending.stream;

  @override
  Future<Result<SaleReceipt>> submit(SaleDraft draft) async {
    final result = await guard('submitSale', () => _remote.submit(draft));
    if (result case Success(:final data)) {
      AppLogger.i(
        '[Sale] ${data.saleId} ${data.amountDzd} DZD'
        '${data.replayed ? ' (replayed)' : ''}',
      );
      _completed.add(CompletedSale(draft: draft, receipt: data));
    }
    return result;
  }

  // The pending sale is a safety net: if the phone's storage fails, the sale
  // still goes on (its key also lives in the confirm screen's state).

  @override
  Future<SaleDraft?> pendingSale() => _safely('read', null, (agentId) {
    return _local.read(agentId);
  });

  @override
  Future<void> savePendingSale(SaleDraft draft) async {
    await _safely('write', null, (agentId) => _local.write(agentId, draft));
    _pending.add(draft);
  }

  @override
  Future<void> clearPendingSale() async {
    await _safely('clear', null, (agentId) => _local.clear(agentId));
    _pending.add(null);
  }

  Future<T> _safely<T>(
    String operation,
    T fallback,
    Future<T> Function(String agentId) body,
  ) async {
    final agentId = _session.agentId;
    if (agentId == null) return fallback;
    try {
      return await body(agentId);
    } catch (e, stackTrace) {
      AppLogger.e(
        '[PendingSale] $operation failed',
        error: e,
        stackTrace: stackTrace,
      );
      return fallback;
    }
  }
}
