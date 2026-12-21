import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/features/visit/domain/entities/offers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Coins: the range the agent may sell now, or "Limite atteinte".
class CoinsOfferTile extends StatelessWidget {
  const CoinsOfferTile({super.key, required this.range, required this.onTap});

  final CoinRange range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!range.canSell) {
      return _OfferTile(
        icon: LucideIcons.coins,
        title: AppStrings.coinPacks,
        subtitle: AppStrings.limitReachedHint,
        trailing: AppStrings.limitReached,
        onTap: null,
      );
    }
    return _OfferTile(
      icon: LucideIcons.coins,
      title: AppStrings.coinsRange(
        Formatters.number(range.lowest),
        Formatters.number(range.highest),
      ),
      subtitle:
          '${AppStrings.coinPrice(Formatters.money(range.coinPriceDzd))}'
          ' · ${AppStrings.commission} ${Formatters.percent(range.commissionRatePercent)}',
      trailing: null,
      onTap: onTap,
    );
  }
}

class PlanTile extends StatelessWidget {
  const PlanTile({super.key, required this.plan, required this.onTap});

  final Plan plan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final expiry = plan.expiresOnIfSold;
    return _OfferTile(
      icon: LucideIcons.crown,
      title: plan.name,
      subtitle: [
        AppStrings.months(plan.durationInMonths),
        expiry == null
            ? AppStrings.planDateOnReceipt
            : AppStrings.expiresOn(Formatters.date(expiry)),
        AppStrings.yourCommission(Formatters.money(plan.commissionDzd)),
      ].join(' · '),
      trailing: Formatters.money(plan.priceDzd),
      onTap: onTap,
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.18),
                  foregroundColor: AppColors.primaryStrong,
                  child: Icon(icon),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(subtitle, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    trailing!,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: enabled
                          ? AppColors.primaryStrong
                          : AppColors.warning,
                    ),
                  ),
                ],
                if (enabled) const Icon(LucideIcons.chevronRightDir),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
