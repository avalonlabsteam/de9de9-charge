import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/theme/app_theme.dart';
import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/features/history/domain/entities/sale_record.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:material_ui/material_ui.dart';

/// One sale: who, what, how much, and the agent's commission.
class SaleRecordTile extends StatelessWidget {
  const SaleRecordTile({super.key, required this.sale, this.showDate = false});

  final SaleRecord sale;

  /// The day too, not only the time (lists not grouped by day).
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCoins = sale.kind == SaleKind.coins;
    final what = isCoins
        ? AppStrings.coins(sale.coins ?? 0)
        : [
            sale.planName ?? AppStrings.plans,
            if (sale.subscriptionExpiresAt != null)
              '${AppStrings.planUntil} ${Formatters.date(sale.subscriptionExpiresAt!)}',
          ].join(' · ');
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.18),
          foregroundColor: AppColors.primaryStrong,
          child: Icon(
            isCoins
                ? Icons.monetization_on_rounded
                : Icons.workspace_premium_rounded,
          ),
        ),
        title: Text(
          sale.professionalDisplayName,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '$what\n${AppStrings.commission} ${Formatters.money(sale.commissionDzd)}',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              Formatters.money(sale.amountDzd),
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryStrong,
              ),
            ),
            Text(
              showDate
                  ? Formatters.dayMonth(sale.createdAt)
                  : Formatters.time(sale.createdAt),
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
