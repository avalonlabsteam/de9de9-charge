import 'package:de9de9_charge/core/di/injector.dart';
import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/location/location_service.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/app_snack_bar.dart';
import 'package:de9de9_charge/core/widgets/failure_view.dart';
import 'package:de9de9_charge/core/widgets/gradient_button.dart';
import 'package:de9de9_charge/core/widgets/info_banner.dart';
import 'package:de9de9_charge/core/widgets/pro_avatar.dart';
import 'package:de9de9_charge/features/home/presentation/cubit/home_cubit.dart';
import 'package:de9de9_charge/features/home/presentation/cubit/home_state.dart';
import 'package:de9de9_charge/features/home/presentation/widgets/day_summary_cards.dart';
import 'package:de9de9_charge/features/sale/presentation/confirm_sale_args.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Ask for the location here rather than on the camera screen, where it
    // would compete with the camera permission. Optional, never blocking.
    sl<LocationService>().warmUp();
  }

  Future<void> _openProfile() async {
    await context.push(AppRoutes.profile);
    // The photo or the figures may have changed there.
    if (mounted) await context.read<HomeCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listenWhen: (previous, current) =>
          current.failure != null && previous.failure != current.failure,
      listener: (context, state) {
        if (state.status == HomeStatus.ready) {
          AppSnackBar.error(context, state.failure!.message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.agent == null
                  ? AppStrings.appName
                  : AppStrings.hello(state.agent!.firstName),
            ),
            actions: [
              IconButton(
                tooltip: AppStrings.history,
                onPressed: () => context.push(AppRoutes.history),
                icon: const Icon(LucideIcons.receiptText),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: InkResponse(
                  onTap: _openProfile,
                  radius: 24,
                  child: Tooltip(
                    message: AppStrings.profileTitle,
                    child: ProAvatar(
                      name: state.agent?.fullName ?? '',
                      photoUrl: state.agent?.photoUrl,
                      size: 38,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: switch (state.status) {
            HomeStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            HomeStatus.failure => FailureView(
              failure: state.failure!,
              onRetry: cubit.load,
            ),
            HomeStatus.ready => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (state.pendingSale case final pending?) ...[
                    InfoBanner(
                      tone: InfoBannerTone.warning,
                      title: AppStrings.pendingSaleTitle,
                      message: AppStrings.pendingSaleBody(
                        pending.professionalDisplayName,
                        Formatters.money(pending.item.priceDzd),
                      ),
                      actionLabel: AppStrings.resume,
                      onAction: () => context.push(
                        AppRoutes.sale,
                        extra: ConfirmSaleArgs(draft: pending),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (state.today case final today?) ...[
                    ToHandOverCard(summary: today),
                    const SizedBox(height: 24),
                    _PeriodTitle(
                      '${AppStrings.today} · ${Formatters.dayHeader(today.date)}',
                    ),
                    PeriodStats(
                      visits: today.visits,
                      sales: today.sales,
                      amountDzd: today.amountDzd,
                      commissionDzd: today.commissionDzd,
                    ),
                    const SizedBox(height: 20),
                    _PeriodTitle(
                      '${AppStrings.thisMonth} · ${Formatters.month(today.date)}',
                    ),
                    PeriodStats(
                      sales: today.monthSales,
                      amountDzd: today.monthAmountDzd,
                      commissionDzd: today.monthCommissionDzd,
                    ),
                  ],
                ],
              ),
            ),
          },
          bottomNavigationBar: state.status == HomeStatus.ready
              ? SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: GradientButton(
                    label: AppStrings.scanButton,
                    icon: LucideIcons.scanQrCode,
                    height: 64,
                    onPressed: () => context.push(AppRoutes.scan),
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _PeriodTitle extends StatelessWidget {
  const _PeriodTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
