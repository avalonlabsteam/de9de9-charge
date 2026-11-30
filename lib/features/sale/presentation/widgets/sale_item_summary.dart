import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_item.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What is being sold, on the confirm screen: the coin stepper, or the plan.
class SaleItemSummary extends StatelessWidget {
  const SaleItemSummary({
    super.key,
    required this.item,
    required this.editable,
    required this.onCoinsChanged,
  });

  final SaleItem item;

  /// The quantity can still change (no key yet).
  final bool editable;
  final ValueChanged<int> onCoinsChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: switch (item) {
          final CoinsItem coins => _CoinsStepper(
            item: coins,
            editable: editable,
            onChanged: onCoinsChanged,
          ),
          final PlanItem plan => _PlanSummary(plan: plan),
        },
      ),
    );
  }
}

class _CoinsStepper extends StatelessWidget {
  const _CoinsStepper({
    required this.item,
    required this.editable,
    required this.onChanged,
  });

  final CoinsItem item;
  final bool editable;
  final ValueChanged<int> onChanged;

  Future<void> _type(BuildContext context) async {
    final controller = TextEditingController(text: '${item.coins}');
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.enterCoins),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: _hint, suffixText: 'pièces'),
          onSubmitted: (text) => Navigator.pop(context, int.tryParse(text)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text(AppStrings.ok),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) onChanged(value);
  }

  String get _hint {
    final range = item.range;
    return AppStrings.coinsStepHint(
      Formatters.number(range.stepCoins),
      Formatters.number(range.lowest),
      Formatters.number(range.highest),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final range = item.range;
    final step = range.stepCoins > 0 ? range.stepCoins : 1;
    // A few round quantities within the agent's range, for one-tap picks.
    final presets =
        {range.lowest, 500, 1000, 2000, range.highest}
            .where(
              (v) => v >= range.lowest && v <= range.highest && v % step == 0,
            )
            .toList()
          ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppStrings.coinsCount, style: textTheme.bodyMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            _RoundButton(
              icon: LucideIcons.minus,
              onPressed: editable && item.coins > range.lowest
                  ? () => onChanged(item.coins - step)
                  : null,
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: editable ? () => _type(context) : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        Formatters.number(item.coins),
                        style: textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryStrong,
                        ),
                      ),
                      Text('pièces', style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            _RoundButton(
              icon: LucideIcons.plus,
              onPressed: editable && item.coins < range.highest
                  ? () => onChanged(item.coins + step)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '$_hint · ${AppStrings.coinPrice(Formatters.money(range.coinPriceDzd))}',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
        if (editable && presets.length > 1) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in presets)
                ChoiceChip(
                  label: Text(Formatters.number(preset)),
                  selected: preset == item.coins,
                  onSelected: (_) => onChanged(preset),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      iconSize: 28,
      style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
      onPressed: onPressed == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onPressed!();
            },
      icon: Icon(icon),
    );
  }
}

class _PlanSummary extends StatelessWidget {
  const _PlanSummary({required this.plan});

  final PlanItem plan;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final expiry = plan.expiresOnIfSold;
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary.withValues(alpha: 0.18),
          foregroundColor: AppColors.primaryStrong,
          child: const Icon(LucideIcons.crown),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${plan.name} · ${AppStrings.months(plan.durationInMonths)}',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                expiry == null
                    ? AppStrings.planDateOnReceipt
                    : '${AppStrings.newExpiry} : ${Formatters.date(expiry)}',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryStrong,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
