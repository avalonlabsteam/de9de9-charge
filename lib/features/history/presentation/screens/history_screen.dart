import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/app_snack_bar.dart';
import 'package:de9de9_charge/core/widgets/failure_view.dart';
import 'package:de9de9_charge/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_charge/features/history/presentation/cubit/history_cubit.dart';
import 'package:de9de9_charge/features/history/presentation/widgets/sale_record_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) {
        context.read<HistoryCubit>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickRange(HistoryState state) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: state.from != null && state.to != null
          ? DateTimeRange(start: state.from!, end: state.to!)
          : null,
    );
    if (range != null && mounted) {
      await context.read<HistoryCubit>().setRange(range.start, range.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HistoryCubit, HistoryState>(
      listenWhen: (previous, current) =>
          current.status == HistoryStatus.ready &&
          current.failure != null &&
          previous.failure != current.failure,
      listener: (context, state) =>
          AppSnackBar.error(context, state.failure!.message),
      builder: (context, state) {
        final cubit = context.read<HistoryCubit>();
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.historyTitle),
            actions: [
              IconButton(
                onPressed: () => _pickRange(state),
                icon: const Icon(LucideIcons.calendarRange),
              ),
            ],
          ),
          body: Column(
            children: [
              _RangeBar(
                state: state,
                onClear: () => cubit.setRange(null, null),
              ),
              Expanded(
                child: switch (state.status) {
                  HistoryStatus.loading => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  HistoryStatus.failure => FailureView(
                    failure: state.failure!,
                    onRetry: cubit.load,
                  ),
                  HistoryStatus.ready => RefreshIndicator(
                    onRefresh: cubit.load,
                    child: state.items.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Center(child: Text(AppStrings.historyEmpty)),
                            ],
                          )
                        : _SalesList(controller: _scroll, state: state),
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

class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.state, required this.onClear});

  final HistoryState state;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final label = state.isFiltered
        ? '${Formatters.date(state.from!)} → ${Formatters.date(state.to!)}'
        : AppStrings.allDates;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          if (state.isFiltered)
            InputChip(
              label: Text(label),
              deleteIcon: const Icon(LucideIcons.x, size: 18),
              onDeleted: onClear,
            )
          else
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          if (state.status == HistoryStatus.ready)
            Text(
              AppStrings.salesCount(state.total),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }
}

/// Sales grouped under a header per day.
class _SalesList extends StatelessWidget {
  const _SalesList({required this.controller, required this.state});

  final ScrollController controller;
  final HistoryState state;

  @override
  Widget build(BuildContext context) {
    final rows = <Object>[];
    DateTime? day;
    for (final sale in state.items) {
      final local = sale.createdAt.toLocal();
      final saleDay = DateTime(local.year, local.month, local.day);
      if (saleDay != day) {
        day = saleDay;
        rows.add(saleDay);
      }
      rows.add(sale);
    }
    return ListView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: rows.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == rows.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final row = rows[index];
        if (row is DateTime) {
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              Formatters.dayHeader(row),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SaleRecordTile(sale: row as SaleRecord),
        );
      },
    );
  }
}
