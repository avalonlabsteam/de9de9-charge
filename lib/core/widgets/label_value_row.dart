import 'package:material_ui/material_ui.dart';

/// `Vendu par ........ Haitham Commercial (COM-0001)`: a label on the left,
/// its value on the right.
///
/// Built to never overflow: the label takes at most [labelShare] of the
/// width, the value takes the rest and wraps onto more lines when it is long
/// (a name, a code), right-aligned.
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.valueStyle,
    this.labelShare = 0.45,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Defaults to the body text, semi-bold.
  final TextStyle? valueStyle;
  final double labelShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * labelShare,
            ),
            child: Text(label, style: textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  valueStyle ??
                  textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
