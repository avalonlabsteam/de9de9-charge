import 'package:de9de9_scanner/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

enum InfoBannerTone { info, warning, danger, success }

/// A tinted box with an icon, a message and an optional action.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = InfoBannerTone.info,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final InfoBannerTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  (Color, IconData) get _style => switch (tone) {
    InfoBannerTone.info => (AppColors.primaryStrong, Icons.info_rounded),
    InfoBannerTone.warning => (AppColors.warning, Icons.warning_amber_rounded),
    InfoBannerTone.danger => (AppColors.danger, Icons.error_rounded),
    InfoBannerTone.success => (AppColors.success, Icons.check_circle_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _style;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      title!,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Text(message, style: textTheme.bodyMedium),
                if (actionLabel != null && onAction != null)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(foregroundColor: color),
                      child: Text(actionLabel!),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
