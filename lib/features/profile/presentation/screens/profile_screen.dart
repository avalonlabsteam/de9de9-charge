import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/routing/app_routes.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:de9de9_charge/core/widgets/app_snack_bar.dart';
import 'package:de9de9_charge/core/widgets/failure_view.dart';
import 'package:de9de9_charge/core/widgets/label_value_row.dart';
import 'package:de9de9_charge/core/widgets/pro_avatar.dart';
import 'package:de9de9_charge/features/auth/domain/entities/agent.dart';
import 'package:de9de9_charge/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_charge/features/home/presentation/widgets/day_summary_cards.dart';
import 'package:de9de9_charge/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Mon profil": who the agent is, their figures, their photo.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pickPhoto(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.camera),
              title: const Text(AppStrings.camera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(LucideIcons.images),
              title: const Text(AppStrings.gallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !context.mounted) return;

    // Resized and re-encoded as JPEG here: well under the server's 10 MB, and
    // an iPhone's HEIC arrives as a plain JPEG.
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (picked == null || !context.mounted) return;
    await context.read<ProfileCubit>().changePhoto(picked.path);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(AppStrings.logout),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await context.read<ProfileCubit>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          current.photoUpdated ||
          (current.status == ProfileStatus.ready &&
              current.failure != null &&
              previous.failure != current.failure),
      listener: (context, state) {
        if (state.photoUpdated) {
          AppSnackBar.success(context, AppStrings.photoUpdated);
        } else if (state.failure case final failure?) {
          AppSnackBar.error(context, failure.message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProfileCubit>();
        final agent = state.agent;
        final summary = state.summary;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.profileTitle)),
          body: switch (state.status) {
            ProfileStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            ProfileStatus.failure => FailureView(
              failure: state.failure!,
              onRetry: cubit.load,
            ),
            ProfileStatus.ready => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _PhotoHeader(
                    agent: agent!,
                    uploading: state.uploading,
                    onChange: () => _pickPhoto(context),
                  ),
                  const SizedBox(height: 20),
                  _IdentityCard(agent: agent),
                  if (summary != null) ...[
                    const SizedBox(height: 20),
                    ToHandOverCard(summary: summary),
                    const SizedBox(height: 20),
                    _Figures(summary: summary),
                  ],
                  const SizedBox(height: 20),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(LucideIcons.fileText),
                          title: const Text(AppStrings.statementTitle),
                          trailing: const Icon(LucideIcons.chevronRightDir),
                          onTap: () => context.push(AppRoutes.statement),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(LucideIcons.receiptText),
                          title: const Text(AppStrings.history),
                          trailing: const Icon(LucideIcons.chevronRightDir),
                          onTap: () => context.push(AppRoutes.history),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(LucideIcons.logOut),
                    label: const Text(AppStrings.logout),
                  ),
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({
    required this.agent,
    required this.uploading,
    required this.onChange,
  });

  final Agent agent;
  final bool uploading;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        GestureDetector(
          onTap: uploading ? null : onChange,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ProAvatar(
                name: agent.fullName,
                photoUrl: agent.photoUrl,
                size: 120,
              ),
              if (uploading)
                const SizedBox.square(
                  dimension: 120,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryStrong,
                  foregroundColor: Colors.white,
                  child: const Icon(LucideIcons.camera, size: 18),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: uploading ? null : onChange,
          child: const Text(AppStrings.changePhoto),
        ),
        Text(
          agent.fullName,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.agent});

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rows = [
      (LucideIcons.idCard, AppStrings.agentCode, agent.code),
      (LucideIcons.phone, AppStrings.phone, agent.phoneNumber),
      (LucideIcons.mail, AppStrings.email, agent.email),
      (
        LucideIcons.percent,
        AppStrings.commissionRate,
        Formatters.percent(agent.commissionRatePercent),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          children: [
            for (final (icon, label, value) in rows)
              if (value.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: LabelValueRow(icon: icon, label: label, value: value),
                ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                AppStrings.identityAdminOnly,
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({required this.summary});

  final DaySummary summary;

  @override
  Widget build(BuildContext context) {
    final title = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(AppStrings.today, style: title),
        const SizedBox(height: 10),
        PeriodStats(
          visits: summary.visits,
          sales: summary.sales,
          amountDzd: summary.amountDzd,
          commissionDzd: summary.commissionDzd,
        ),
        const SizedBox(height: 20),
        Text(AppStrings.thisMonth, style: title),
        const SizedBox(height: 10),
        PeriodStats(
          sales: summary.monthSales,
          amountDzd: summary.monthAmountDzd,
          commissionDzd: summary.monthCommissionDzd,
        ),
      ],
    );
  }
}
