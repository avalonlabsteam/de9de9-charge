import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/gradient_button.dart';
import 'package:de9de9_charge/core/widgets/info_banner.dart';
import 'package:de9de9_charge/core/widgets/pro_avatar.dart';
import 'package:de9de9_charge/features/sale/presentation/confirm_sale_args.dart';
import 'package:de9de9_charge/features/sale/presentation/cubit/confirm_sale_cubit.dart';
import 'package:de9de9_charge/features/sale/presentation/widgets/sale_item_summary.dart';
import 'package:de9de9_charge/features/sale/presentation/widgets/sale_receipt_view.dart';
import 'package:de9de9_charge/features/visit/presentation/widgets/visit_countdown.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The safety step: there is no undo for the agent. Shows who, what and how
/// much cash, then becomes the receipt once the server answers.
class ConfirmSaleScreen extends StatelessWidget {
  const ConfirmSaleScreen({super.key, required this.fromVisit});

  final bool fromVisit;

  Future<void> _confirmLeave(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.pendingSaleTitle),
        content: const Text(AppStrings.leavePendingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.stay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.leave),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConfirmSaleCubit, ConfirmSaleState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ConfirmSaleStatus.completed) {
          HapticFeedback.heavyImpact();
        }
      },
      builder: (context, state) {
        final receipt = state.receipt;
        return PopScope(
          canPop: !state.isUnresolved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmLeave(context);
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(receipt == null ? AppStrings.confirmTitle : ''),
              automaticallyImplyLeading: receipt == null,
            ),
            body: receipt != null
                ? SaleReceiptView(receipt: receipt, fromVisit: fromVisit)
                : _ConfirmBody(state: state, fromVisit: fromVisit),
            bottomNavigationBar: receipt != null
                ? null
                : SafeArea(
                    minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: _ConfirmButton(state: state),
                  ),
          ),
        );
      },
    );
  }
}

class _ConfirmBody extends StatelessWidget {
  const _ConfirmBody({required this.state, required this.fromVisit});

  final ConfirmSaleState state;
  final bool fromVisit;

  /// The offer changed on the server: back to the visit, which reloads it
  /// (or a new scan when this sale was resumed from home).
  void _reloadVisit(BuildContext context) {
    if (fromVisit) {
      context.pop(ConfirmSaleExit.reloadVisit);
    } else {
      context.go(AppRoutes.scan);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final draft = state.draft;
    final failure = state.failure;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Center(
          child: ProAvatar(
            name: draft.professionalDisplayName,
            photoUrl: draft.professionalPhotoUrl,
            size: 120,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          draft.professionalDisplayName,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (!draft.isKeyed) ...[
          const SizedBox(height: 8),
          Center(child: VisitCountdown(deadline: draft.visitDeadline)),
        ],
        const SizedBox(height: 20),
        SaleItemSummary(
          item: draft.item,
          editable: state.canEditQuantity,
          onCoinsChanged: context.read<ConfirmSaleCubit>().setCoins,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              Text(
                AppStrings.collectCash(Formatters.money(draft.item.priceDzd)),
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.commissionLine(
                  Formatters.money(draft.item.commissionDzd),
                  Formatters.money(draft.item.toHandOverDzd),
                ),
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (state.status == ConfirmSaleStatus.uncertain) ...[
          InfoBanner(
            tone: InfoBannerTone.warning,
            title: failure?.message,
            message: AppStrings.transientHint,
          ),
          const SizedBox(height: 12),
        ],
        if (state.status == ConfirmSaleStatus.refused && failure != null) ...[
          InfoBanner(
            tone: InfoBannerTone.danger,
            message: failure.message,
            actionLabel: failure.code.requiresRescan
                ? AppStrings.scanAgain
                : failure.code.requiresVisitReload
                ? AppStrings.reloadVisit
                : null,
            onAction: failure.code.requiresRescan
                ? () => context.go(AppRoutes.scan)
                : failure.code.requiresVisitReload
                ? () => _reloadVisit(context)
                : null,
          ),
          const SizedBox(height: 12),
        ],
        const InfoBanner(message: AppStrings.noUndo),
      ],
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.state});

  final ConfirmSaleState state;

  @override
  Widget build(BuildContext context) {
    final retrying = state.draft.isKeyed;
    // After a refusal that needs a new scan (visit expired, pro gone) or a
    // fresh offer (range or plan changed), the same sale cannot succeed: the
    // banner offers the way out instead. Changing the quantity re-enables it.
    final code = state.failure?.code;
    final blocked =
        state.status == ConfirmSaleStatus.refused &&
        code != null &&
        (code.requiresRescan || code.requiresVisitReload);
    return GradientButton(
      label: retrying ? AppStrings.retrySameSale : AppStrings.confirmButton,
      icon: retrying ? LucideIcons.refreshCw : LucideIcons.banknote,
      loading: state.status == ConfirmSaleStatus.submitting,
      height: 64,
      onPressed: blocked ? null : context.read<ConfirmSaleCubit>().confirm,
    );
  }
}
