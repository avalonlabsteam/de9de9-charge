import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:de9de9_charge/core/theme/system_bars.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// The style Flutter last sent to the system for the status bar.
  Future<SystemUiOverlayStyle> barsOf(
    WidgetTester tester, {
    required ThemeMode mode,
    required Widget screen,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        builder: (context, child) => SystemBars(child: child!),
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
    return SystemChrome.latestStyle!;
  }

  const withAppBar = Scaffold(
    appBar: PreferredSize(
      preferredSize: Size.fromHeight(56),
      child: _ThemedAppBar(),
    ),
    body: SizedBox.expand(),
  );
  const withoutAppBar = Scaffold(body: SafeArea(child: Text('Login')));

  for (final (mode, icons) in [
    (ThemeMode.light, Brightness.dark),
    (ThemeMode.dark, Brightness.light),
  ]) {
    testWidgets('${mode.name} mode, app bar: ${icons.name} icons', (
      tester,
    ) async {
      final bars = await barsOf(tester, mode: mode, screen: withAppBar);
      expect(bars.statusBarIconBrightness, icons);
      expect(bars.systemNavigationBarIconBrightness, icons);
    });

    testWidgets('${mode.name} mode, no app bar: ${icons.name} icons', (
      tester,
    ) async {
      final bars = await barsOf(tester, mode: mode, screen: withoutAppBar);
      expect(bars.statusBarIconBrightness, icons);
      // iOS reads the brightness of what is behind the text: the opposite.
      expect(
        bars.statusBarBrightness,
        icons == Brightness.dark ? Brightness.light : Brightness.dark,
      );
    });
  }

  testWidgets('over the camera: light icons even in light mode', (
    tester,
  ) async {
    final bars = await barsOf(
      tester,
      mode: ThemeMode.light,
      screen: Scaffold(
        appBar: AppBar(systemOverlayStyle: AppTheme.systemBarsOverCamera),
        body: const ColoredBox(color: Colors.black),
      ),
    );
    expect(bars.statusBarIconBrightness, Brightness.light);
  });
}

class _ThemedAppBar extends StatelessWidget {
  const _ThemedAppBar();

  @override
  Widget build(BuildContext context) => AppBar(title: const Text('Titre'));
}
