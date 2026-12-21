import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/widgets/app_snack_bar.dart';
import 'package:de9de9_charge/core/widgets/info_banner.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_draft.dart';
import 'package:de9de9_charge/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_charge/features/sale/presentation/confirm_sale_args.dart';
import 'package:de9de9_charge/features/visit/domain/entities/visit.dart';
import 'package:de9de9_charge/features/visit/presentation/cubit/visit_cubit.dart';
import 'package:de9de9_charge/features/visit/presentation/widgets/offer_tiles.dart';
import 'package:de9de9_charge/features/visit/presentation/widgets/professional_header.dart';
import 'package:de9de9_charge/features/visit/presentation/widgets/visit_countdown.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The scanned pro, and the only things the agent may sell them.
class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key});

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  late bool _expired = context.read<VisitCubit>().state.visit.isExpiredAt(
    DateTime.now(),
  );

  Future<void> _sell(Visit visit, SaleItem item) async {
    final cubit = context.read<VisitCubit>();
    final pending = await cubit.pendingSale();
    if (!mounted) return;

    final ConfirmSaleArgs args;
    if (pending != null) {
      // Finish the sale that has no receipt before starting another one.
      AppSnackBar.error(context, AppStrings.pendingSaleFirst);
      args = ConfirmSaleArgs(
        draft: pending,
        fromVisit: pending.visitId == visit.visitId,
      );
    } else {
      args = ConfirmSaleArgs(
        draft: SaleDraft.forVisit(visit, item),
        fromVisit: true,
      );
    }
    final exit = await context.push<ConfirmSaleExit>(
      AppRoutes.sale,
      extra: args,
    );
    if (exit == ConfirmSaleExit.reloadVisit) await cubit.reload();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocConsumer<VisitCubit, VisitState>(
      listenWhen: (previous, current) =>
          previous.visit.visitId != current.visit.visitId ||
          (current.failure != null && previous.failure != current.failure),
      listener: (context, state) {
        if (state.failure case final failure?) {
          AppSnackBar.error(context, failure.message);
        } else {
          // A fresh visit: a new 30 minutes.
          setState(() => _expired = false);
        }
      },
      builder: (context, state) {
        final visit = state.visit;
        final canSell = !_expired && !state.reloading;
        final range = visit.coinRange;
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => context.go(AppRoutes.home),
              icon: const Icon(LucideIcons.x),
            ),
            title: VisitCountdown(
              key: ValueKey(visit.visitId),
              compact: true,
              deadline: visit.deadline,
              onExpired: () => setState(() => _expired = true),
            ),
            actions: [
              IconButton(
                tooltip: AppStrings.reloadVisit,
                onPressed: state.reloading
                    ? null
                    : context.read<VisitCubit>().reload,
                icon: state.reloading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(LucideIcons.refreshCw),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              ProfessionalHeader(professional: visit.professional),
              const SizedBox(height: 16),
              const InfoBanner(message: AppStrings.checkIdentity),
              const SizedBox(height: 16),
              ProfessionalStatus(professional: visit.professional),
              if (_expired) ...[
                const SizedBox(height: 16),
                InfoBanner(
                  tone: InfoBannerTone.danger,
                  message: AppStrings.visitExpiredBanner,
                  actionLabel: AppStrings.scanAgain,
                  onAction: () => context.pushReplacement(AppRoutes.scan),
                ),
              ],
              if (!visit.hasOffers) ...[
                const SizedBox(height: 24),
                Text(
                  AppStrings.noOffers,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
              ],
              if (range != null) ...[
                _SectionTitle(AppStrings.coinPacks),
                CoinsOfferTile(
                  range: range,
                  onTap: canSell && range.canSell
                      ? () => _sell(visit, CoinsItem.first(range))
                      : null,
                ),
              ],
              if (visit.plans.isNotEmpty) ...[
                _SectionTitle(AppStrings.plans),
                for (final plan in visit.plans)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlanTile(
                      plan: plan,
                      onTap: canSell
                          ? () => _sell(visit, SaleItem.plan(plan))
                          : null,
                    ),
                  ),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: OutlinedButton.icon(
              onPressed: () => context.pushReplacement(AppRoutes.scan),
              icon: const Icon(LucideIcons.scanQrCode),
              label: const Text(AppStrings.scanAnother),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
