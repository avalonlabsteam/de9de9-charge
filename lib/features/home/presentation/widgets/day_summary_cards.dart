import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/theme/app_theme.dart';
import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';
import 'package:material_ui/material_ui.dart';

/// "À remettre": the cash the agent owes the company (commission already
/// taken out), and how much more they may collect today.
class ToHandOverCard extends StatelessWidget {
  const ToHandOverCard({super.key, required this.summary});

  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.payments_rounded, color: white),
              const SizedBox(width: 8),
              Text(
                AppStrings.toHandOver,
                style: textTheme.titleMedium?.copyWith(color: white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.money(summary.cashHeldDzd),
            style: textTheme.displaySmall?.copyWith(
              color: white,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.toHandOverHint,
            style: textTheme.bodySmall?.copyWith(
              color: white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          if (summary.hasDailyLimit) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: summary.dailyLimitUsage,
                minHeight: 8,
                color: white,
                backgroundColor: white.withValues(alpha: 0.25),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${AppStrings.remainingToday} : '
              '${Formatters.money(summary.remainingTodayDzd ?? 0)} / '
              '${Formatters.money(summary.dailyCashLimitDzd!)}',
              style: textTheme.bodyMedium?.copyWith(color: white),
            ),
          ] else
            Text(
              AppStrings.noDailyLimit,
              style: textTheme.bodyMedium?.copyWith(color: white),
            ),
        ],
      ),
    );
  }
}

/// Sales, cash collected and commission over a period (today, this month),
/// plus visits when known.
class PeriodStats extends StatelessWidget {
  const PeriodStats({
    super.key,
    required this.sales,
    required this.amountDzd,
    required this.commissionDzd,
    this.visits,
  });

  final int? visits;
  final int sales;
  final int amountDzd;
  final int commissionDzd;

  @override
  Widget build(BuildContext context) {
    final stats = [
      if (visits != null)
        (
          Icons.storefront_rounded,
          AppStrings.visits,
          Formatters.number(visits!),
        ),
      (Icons.point_of_sale_rounded, AppStrings.sales, Formatters.number(sales)),
      (
        Icons.account_balance_wallet_rounded,
        AppStrings.collected,
        Formatters.money(amountDzd),
      ),
      (
        Icons.savings_rounded,
        AppStrings.commission,
        Formatters.money(commissionDzd),
      ),
    ];
    return Row(
      children: [
        for (final (index, (icon, label, value)) in stats.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _Stat(icon: icon, label: label, value: value),
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.primaryStrong),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(label, style: textTheme.bodySmall, maxLines: 1),
          ],
        ),
      ),
    );
  }
}
