import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/info_banner.dart';
import 'package:de9de9_charge/core/widgets/label_value_row.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_receipt.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Encaissez 1 000 DA", the receipt, and where to go next.
class SaleReceiptView extends StatelessWidget {
  const SaleReceiptView({
    super.key,
    required this.receipt,
    required this.fromVisit,
  });

  final SaleReceipt receipt;
  final bool fromVisit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rows = <(String, String)>[
      if (receipt.kind == SaleKind.coins)
        (AppStrings.coinPacks, AppStrings.coins(receipt.coins ?? 0))
      else ...[
        (AppStrings.plans, receipt.planName ?? ''),
        if (receipt.subscriptionExpiresAt != null)
          (
            AppStrings.planUntil,
            Formatters.date(receipt.subscriptionExpiresAt!),
          ),
      ],
      (AppStrings.paidCash, Formatters.money(receipt.amountDzd)),
      (
        AppStrings.commissionWithRate(
          Formatters.percent(receipt.commissionRatePercent),
        ),
        Formatters.money(receipt.commissionDzd),
      ),
      (AppStrings.toHandOver, Formatters.money(receipt.toHandOverDzd)),
      (
        AppStrings.soldBy,
        receipt.commercialCode.isEmpty
            ? receipt.commercialName
            : '${receipt.commercialName} (${receipt.commercialCode})',
      ),
      (Formatters.dateTime(receipt.createdAt), '#${_shortId(receipt.saleId)}'),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          const Icon(
            LucideIcons.circleCheckBig,
            size: 88,
            color: AppColors.success,
          ),
          const SizedBox(height: 12),
          Text(
            AppStrings.saleRecorded,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.collectNowWithCommission(
              Formatters.money(receipt.amountDzd),
              Formatters.money(receipt.commissionDzd),
            ),
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            receipt.professionalDisplayName,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          if (receipt.replayed) ...[
            const SizedBox(height: 16),
            const InfoBanner(message: AppStrings.receiptReplayed),
          ],
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final (label, value) in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: LabelValueRow(label: label, value: value),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          if (fromVisit) ...[
            FilledButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(LucideIcons.circlePlus),
              label: const Text(AppStrings.anotherSaleSamePro),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: () => context.go(AppRoutes.scan),
            icon: const Icon(LucideIcons.scanQrCode),
            label: const Text(AppStrings.scanAnother),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: const Text(AppStrings.backHome),
          ),
        ],
      ),
    );
  }

  static String _shortId(String id) =>
      id.length <= 8 ? id : id.substring(0, 8).toUpperCase();
}
