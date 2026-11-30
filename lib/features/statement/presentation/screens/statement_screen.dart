import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/failure_view.dart';
import 'package:de9de9_charge/core/widgets/label_value_row.dart';
import 'package:de9de9_charge/features/history/presentation/widgets/sale_record_tile.dart';
import 'package:de9de9_charge/features/statement/domain/entities/monthly_statement.dart';
import 'package:de9de9_charge/features/statement/presentation/cubit/statement_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Relevé du mois": what the agent sold, earned, owed and handed over.
class StatementScreen extends StatelessWidget {
  const StatementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatementCubit, StatementState>(
      builder: (context, state) {
        final cubit = context.read<StatementCubit>();
        final month = state.month ?? state.statement?.month;
        final statement = state.statement;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.statementTitle)),
          body: Column(
            children: [
              _MonthBar(
                label: month == null ? '' : Formatters.month(month),
                loading: state.status == StatementStatus.loading,
                onPrevious: cubit.previousMonth,
                onNext: cubit.canGoNext ? cubit.nextMonth : null,
              ),
              if (state.status == StatementStatus.loading && statement != null)
                const LinearProgressIndicator(minHeight: 2),
              Expanded(
                child: switch (state.status) {
                  StatementStatus.failure => FailureView(
                    failure: state.failure!,
                    onRetry: cubit.retry,
                  ),
                  _ when statement == null => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  _ => RefreshIndicator(
                    onRefresh: cubit.retry,
                    child: _StatementBody(statement: statement),
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.label,
    required this.loading,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final bool loading;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: loading ? null : onPrevious,
            icon: const Icon(LucideIcons.chevronLeftDir),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: loading ? null : onNext,
            icon: const Icon(LucideIcons.chevronRightDir),
          ),
        ],
      ),
    );
  }
}

class _StatementBody extends StatelessWidget {
  const _StatementBody({required this.statement});

  final MonthlyStatement statement;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totals = statement.totals;
    final section = textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        _OwedNowCard(amountDzd: statement.cashHeldDzd),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _Row(AppStrings.sales, Formatters.number(totals.sales)),
                _Row(AppStrings.collected, Formatters.money(totals.amountDzd)),
                _Row(
                  AppStrings.commission,
                  Formatters.money(totals.commissionDzd),
                ),
                _Row(
                  AppStrings.toHandOver,
                  Formatters.money(totals.toHandOverDzd),
                ),
                _Row(
                  AppStrings.settled,
                  Formatters.money(totals.settledDzd),
                  strong: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(AppStrings.settlements, style: section),
        const SizedBox(height: 10),
        if (statement.settlements.isEmpty)
          Text(AppStrings.noSettlements, style: textTheme.bodyMedium)
        else
          for (final settlement in statement.settlements)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1F2E9D5B),
                    foregroundColor: AppColors.success,
                    child: Icon(LucideIcons.handshake),
                  ),
                  title: Text(
                    Formatters.money(settlement.amountDzd),
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    [
                      Formatters.dateTime(settlement.createdAt),
                      ?settlement.note,
                    ].join('\n'),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 24),
        Text(
          '${AppStrings.sales} (${Formatters.number(statement.sales.length)})',
          style: section,
        ),
        const SizedBox(height: 10),
        if (statement.sales.isEmpty)
          Text(AppStrings.noSalesThisMonth, style: textTheme.bodyMedium)
        else
          for (final sale in statement.sales)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SaleRecordTile(sale: sale, showDate: true),
            ),
      ],
    );
  }
}

class _OwedNowCard extends StatelessWidget {
  const _OwedNowCard({required this.amountDzd});

  final int amountDzd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.owedNow,
            style: textTheme.titleSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.money(amountDzd),
            style: textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LabelValueRow(
        label: label,
        value: value,
        valueStyle: textTheme.bodyLarge?.copyWith(
          fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
          color: strong ? AppColors.success : null,
        ),
      ),
    );
  }
}
