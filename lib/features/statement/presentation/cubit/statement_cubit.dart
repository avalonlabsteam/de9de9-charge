import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/statement/domain/entities/monthly_statement.dart';
import 'package:de9de9_scanner/features/statement/domain/usecases/get_monthly_statement_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum StatementStatus { loading, ready, failure }

final class StatementState extends Equatable {
  const StatementState({
    this.status = StatementStatus.loading,
    this.statement,
    this.month,
    this.failure,
  });

  final StatementStatus status;
  final MonthlyStatement? statement;

  /// The month asked for (null: the current one, as the server sees it).
  final DateTime? month;
  final AppFailure? failure;

  @override
  List<Object?> get props => [status, statement, month, failure];
}

/// One month's statement, with the previous and next months a tap away.
class StatementCubit extends Cubit<StatementState> {
  StatementCubit(this._getStatement, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const StatementState());

  final GetMonthlyStatementUseCase _getStatement;
  final DateTime Function() _clock;

  /// Bumped on every request, so a slow answer for a month left behind is
  /// dropped.
  int _generation = 0;

  Future<void> load({DateTime? month}) async {
    final generation = ++_generation;
    emit(StatementState(month: month, statement: state.statement));
    final result = await _getStatement(month: month);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Success(:final data):
        emit(
          StatementState(
            status: StatementStatus.ready,
            statement: data,
            month: data.month,
          ),
        );
      case Failure(:final failure):
        emit(
          StatementState(
            status: StatementStatus.failure,
            month: month,
            failure: failure,
          ),
        );
    }
  }

  DateTime get _shown {
    final shown = state.month ?? state.statement?.month;
    if (shown != null) return shown;
    final now = _clock();
    return DateTime(now.year, now.month);
  }

  /// No statement for a month that has not started.
  bool get canGoNext {
    final now = _clock();
    final shown = _shown;
    return shown.year < now.year ||
        (shown.year == now.year && shown.month < now.month);
  }

  Future<void> previousMonth() {
    final shown = _shown;
    return load(month: DateTime(shown.year, shown.month - 1));
  }

  Future<void> nextMonth() async {
    if (!canGoNext) return;
    final shown = _shown;
    await load(month: DateTime(shown.year, shown.month + 1));
  }

  Future<void> retry() => load(month: state.month);
}
