import 'dart:async';

import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/home/domain/usecases/agent_day_use_cases.dart';
import 'package:de9de9_scanner/features/home/presentation/cubit/home_state.dart';
import 'package:de9de9_scanner/features/sale/domain/usecases/pending_sale_use_cases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The agent's day. Follows sales made on other screens through the sale
/// streams, so nobody has to tell it to refresh.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this._getAgentDay,
    required this._getTodaySummary,
    required this._getPendingSale,
    required WatchPendingSaleUseCase watchPendingSale,
    required WatchCompletedSalesUseCase watchCompletedSales,
  }) : super(const HomeState()) {
    _subscriptions = [
      watchCompletedSales().listen((_) => refreshSummary()),
      watchPendingSale().listen(
        (draft) => emit(state.copyWith(pendingSale: () => draft)),
      ),
    ];
  }

  final GetAgentDayUseCase _getAgentDay;
  final GetTodaySummaryUseCase _getTodaySummary;
  final GetPendingSaleUseCase _getPendingSale;
  late final List<StreamSubscription<Object?>> _subscriptions;

  Future<void> load() async {
    if (state.agent == null) emit(state.copyWith(status: HomeStatus.loading));

    final pending = await _getPendingSale();
    final result = await _getAgentDay();
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: HomeStatus.ready,
            agent: data.agent,
            today: data.today,
            pendingSale: () => pending,
          ),
        );
      case Failure(:final failure):
        if (failure.endsSession) return;
        emit(
          state.copyWith(
            // Keep showing the last figures if we had some.
            status: state.agent == null ? HomeStatus.failure : HomeStatus.ready,
            failure: failure,
            pendingSale: () => pending,
          ),
        );
    }
  }

  /// Only today's figures (after a sale).
  Future<void> refreshSummary() async {
    final result = await _getTodaySummary();
    if (isClosed) return;
    if (result case Success(:final data)) emit(state.copyWith(today: data));
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    return super.close();
  }
}
