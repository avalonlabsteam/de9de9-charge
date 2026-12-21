import 'package:de9de9_charge/core/error/app_failure.dart';
import 'package:de9de9_charge/features/auth/domain/entities/agent.dart';
import 'package:de9de9_charge/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_draft.dart';
import 'package:equatable/equatable.dart';

enum HomeStatus { loading, ready, failure }

final class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.agent,
    this.today,
    this.pendingSale,
    this.failure,
  });

  final HomeStatus status;
  final Agent? agent;
  final DaySummary? today;

  /// A sale sent without a receipt: shown first, to be resumed.
  final SaleDraft? pendingSale;
  final AppFailure? failure;

  HomeState copyWith({
    HomeStatus? status,
    Agent? agent,
    DaySummary? today,
    SaleDraft? Function()? pendingSale,
    AppFailure? failure,
  }) => HomeState(
    status: status ?? this.status,
    agent: agent ?? this.agent,
    today: today ?? this.today,
    pendingSale: pendingSale == null ? this.pendingSale : pendingSale(),
    failure: failure,
  );

  @override
  List<Object?> get props => [status, agent, today, pendingSale, failure];
}
