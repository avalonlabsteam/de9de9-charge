import 'dart:io';

import 'package:de9de9_charge/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the app draws Lucide icons only (no Material `Icons.`)', () {
    final offenders = <String>[];
    final materialIcon = RegExp(r'(?<![A-Za-z])Icons\.[a-z]');
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        if (materialIcon.hasMatch(code)) {
          offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Use LucideIcons instead');
  });

  for (final (platform, icon) in [
    (TargetPlatform.android, LucideIcons.arrowLeftDir),
    (TargetPlatform.iOS, LucideIcons.chevronLeftDir),
  ]) {
    testWidgets('the app bar back button is Lucide on ${platform.name}', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          theme: AppTheme.light().copyWith(platform: platform),
          home: const Scaffold(),
        ),
      );
      navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(appBar: AppBar(title: const Text('Page'))),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(icon), findsOneWidget);
    });
  }
}
