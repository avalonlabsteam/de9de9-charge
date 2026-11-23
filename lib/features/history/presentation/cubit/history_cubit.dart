import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_scanner/features/history/domain/usecases/get_my_sales_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum HistoryStatus { loading, ready, failure }

final class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.loading,
    this.items = const [],
    this.page = 0,
    this.total = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.from,
    this.to,
    this.failure,
  });

  final HistoryStatus status;
  final List<SaleRecord> items;
  final int page;
  final int total;
  final bool hasMore;
  final bool loadingMore;
  final DateTime? from;
  final DateTime? to;
  final AppFailure? failure;

  bool get isFiltered => from != null || to != null;

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    total,
    hasMore,
    loadingMore,
    from,
    to,
    failure,
  ];
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._getMySales) : super(const HistoryState());

  final GetMySalesUseCase _getMySales;

  /// Bumped on every new query, so a late page of an old one is dropped.
  int _generation = 0;

  Future<void> load() => _loadFirstPage(from: state.from, to: state.to);

  Future<void> setRange(DateTime? from, DateTime? to) =>
      _loadFirstPage(from: from, to: to);

  Future<void> _loadFirstPage({DateTime? from, DateTime? to}) async {
    final generation = ++_generation;
    emit(
      HistoryState(
        from: from,
        to: to,
        // Keep the list on a pull-to-refresh of the same query.
        items: from == state.from && to == state.to ? state.items : const [],
        status: from == state.from && to == state.to && state.items.isNotEmpty
            ? HistoryStatus.ready
            : HistoryStatus.loading,
      ),
    );
    final result = await _getMySales(page: 1, from: from, to: to);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final data):
        emit(
          HistoryState(
            status: HistoryStatus.ready,
            items: data.items,
            page: data.page,
            total: data.total,
            hasMore: data.hasMore,
            from: from,
            to: to,
          ),
        );
      case Failure(:final failure):
        emit(
          HistoryState(
            status: HistoryStatus.failure,
            failure: failure,
            from: from,
            to: to,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (state.status != HistoryStatus.ready ||
        !state.hasMore ||
        state.loadingMore) {
      return;
    }
    final generation = _generation;
    final current = state;
    emit(_copy(current, loadingMore: true));

    final result = await _getMySales(
      page: current.page + 1,
      from: current.from,
      to: current.to,
    );
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final data):
        emit(
          HistoryState(
            status: HistoryStatus.ready,
            items: [...current.items, ...data.items],
            page: data.page,
            total: data.total,
            hasMore: data.hasMore && data.items.isNotEmpty,
            from: current.from,
            to: current.to,
          ),
        );
      case Failure(:final failure):
        emit(_copy(current, loadingMore: false, failure: failure));
    }
  }

  static HistoryState _copy(
    HistoryState s, {
    required bool loadingMore,
    AppFailure? failure,
  }) => HistoryState(
    status: s.status,
    items: s.items,
    page: s.page,
    total: s.total,
    hasMore: s.hasMore,
    loadingMore: loadingMore,
    from: s.from,
    to: s.to,
    failure: failure,
  );
}
