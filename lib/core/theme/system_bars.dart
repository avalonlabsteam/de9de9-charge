import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The system bars (status bar, navigation bar) for the current light or
/// dark mode, on every screen.
///
/// Placed above the whole app, so a screen without an app bar (login) still
/// gets icons that show. A screen's own app bar sits closer to the status bar
/// and wins: the camera screen keeps its light icons.
class SystemBars extends StatelessWidget {
  const SystemBars({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemBarsFor(Theme.of(context).brightness),
      child: child,
    );
  }
}
