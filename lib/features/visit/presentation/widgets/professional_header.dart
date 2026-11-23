import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/theme/app_theme.dart';
import 'package:de9de9_scanner/core/utils/formatters.dart';
import 'package:de9de9_scanner/core/widgets/pro_avatar.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/professional.dart';
import 'package:material_ui/material_ui.dart';

/// The pro's photo and display name, **large**: the agent checks it is the
/// right person before taking money.
class ProfessionalHeader extends StatelessWidget {
  const ProfessionalHeader({super.key, required this.professional});

  final Professional professional;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        ProAvatar(
          name: professional.displayName,
          photoUrl: professional.photoUrl,
          size: 132,
        ),
        const SizedBox(height: 14),
        Text(
          professional.displayName,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (professional.wilaya case final wilaya?) ...[
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place_rounded, size: 18),
              const SizedBox(width: 4),
              Flexible(child: Text(wilaya, style: textTheme.bodyLarge)),
            ],
          ),
        ],
      ],
    );
  }
}

/// The pro's current plan: its name, whether it is active, its end date.
class ProfessionalStatus extends StatelessWidget {
  const ProfessionalStatus({super.key, required this.professional});

  final Professional professional;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sub = professional.subscription;
    final String? detail;
    if (sub == null) {
      detail = null;
    } else {
      final expiry = sub.expiresOn == null
          ? null
          : AppStrings.expiresOn(Formatters.date(sub.expiresOn!));
      detail = sub.isActive
          ? expiry
          : [AppStrings.planInactive, ?expiry].join(' · ');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.primaryStrong,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.currentPlan, style: textTheme.bodySmall),
                  Text(
                    sub?.name ?? AppStrings.noPlan,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (detail != null) Text(detail, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
