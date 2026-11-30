import 'dart:async';

import 'package:de9de9_charge/core/l10n/app_strings.dart';
import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/utils/formatters.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Visite valide encore 28:04", ticking. Turns amber in the last 5 minutes,
/// red once expired, and calls [onExpired] once.
///
/// [compact] (an app bar's title, where room is short): a pill with the time
/// only, `⏱ 28:04`; the full sentence is its tooltip and what a screen reader
/// says.
class VisitCountdown extends StatefulWidget {
  const VisitCountdown({
    super.key,
    required this.deadline,
    this.onExpired,
    this.compact = false,
  });

  final DateTime deadline;
  final VoidCallback? onExpired;
  final bool compact;

  @override
  State<VisitCountdown> createState() => _VisitCountdownState();
}

class _VisitCountdownState extends State<VisitCountdown> {
  Timer? _timer;
  bool _expiredNotified = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final expired = !DateTime.now().isBefore(widget.deadline);
    if (expired && !_expiredNotified) {
      _expiredNotified = true;
      _timer?.cancel();
      widget.onExpired?.call();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.deadline.difference(DateTime.now());
    final expired = left <= Duration.zero;
    final color = expired
        ? AppColors.danger
        : left < const Duration(minutes: 5)
        ? AppColors.warning
        : AppColors.primaryStrong;

    final sentence = expired
        ? AppStrings.errorVisitExpired
        : AppStrings.visitValidFor(Formatters.countdown(left));
    final label = !widget.compact
        ? sentence
        : expired
        ? AppStrings.visitExpiredShort
        : Formatters.countdown(left);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.timer, size: 18, color: color),
        const SizedBox(width: 6),
        // Never wider than the room it is given: a narrow phone or a large
        // system font cuts it rather than overflowing.
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: widget.compact ? 16 : 15,
              fontWeight: FontWeight.w600,
              // Digits of one width: the time does not jiggle as it ticks.
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
    if (!widget.compact) return content;

    return Tooltip(
      message: sentence,
      child: Semantics(
        label: sentence,
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: content,
        ),
      ),
    );
  }
}
