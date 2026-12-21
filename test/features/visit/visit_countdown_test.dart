import 'package:de9de9_charge/features/visit/presentation/widgets/visit_countdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// A narrow phone (320 px) with the system text enlarged.
  Future<void> pumpNarrow(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: child,
        ),
      ),
    );
  }

  testWidgets('fits the visit app bar (close + refresh) without overflow', (
    tester,
  ) async {
    await pumpNarrow(
      tester,
      Scaffold(
        appBar: AppBar(
          leading: const IconButton(onPressed: null, icon: Icon(LucideIcons.x)),
          title: VisitCountdown(
            compact: true,
            deadline: DateTime.now().add(const Duration(minutes: 30)),
          ),
          actions: const [
            IconButton(onPressed: null, icon: Icon(LucideIcons.refreshCw)),
          ],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining(':'), findsOneWidget);
  });

  testWidgets('the full sentence is cut, not overflowing, in a tight box', (
    tester,
  ) async {
    await pumpNarrow(
      tester,
      Scaffold(
        body: Center(
          child: SizedBox(
            width: 150,
            child: VisitCountdown(
              deadline: DateTime.now().add(const Duration(minutes: 30)),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Visite valide encore'), findsOneWidget);
  });
}
