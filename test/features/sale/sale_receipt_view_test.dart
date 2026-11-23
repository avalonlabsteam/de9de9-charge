import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_receipt.dart';
import 'package:de9de9_scanner/features/sale/presentation/widgets/sale_receipt_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  /// The receipt on a narrow phone (320 px, about a PLC110) with the system
  /// text enlarged.
  Future<void> pumpReceipt(WidgetTester tester, SaleReceipt receipt) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 900),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: SaleReceiptView(receipt: receipt, fromVisit: true),
          ),
        ),
      ),
    );
  }

  SaleReceipt receipt({
    String commercialName = 'Haitham comercial',
    String planName = 'Pro annuel',
  }) => SaleReceipt(
    saleId: '0f7a9c2e-1d3b-4c5a-9e8f-123456789abc',
    kind: SaleKind.plan,
    professionalDisplayName: 'Yacine H.',
    subscriptionTypeId: 3,
    planName: planName,
    subscriptionExpiresAt: DateTime.utc(2027, 12, 18, 14, 5),
    amountDzd: 12000,
    commissionRatePercent: 7.5,
    commissionDzd: 900,
    toHandOverDzd: 11100,
    paymentMethod: 'Cash',
    commercialName: commercialName,
    commercialCode: 'COM-0001',
    createdAt: DateTime.utc(2026, 11, 18, 14, 3, 40),
    replayed: true,
  );

  testWidgets('a long seller name wraps instead of overflowing', (
    tester,
  ) async {
    await pumpReceipt(tester, receipt());

    expect(tester.takeException(), isNull);
    expect(find.text('Haitham comercial (COM-0001)'), findsOneWidget);
  });

  testWidgets('very long values on every row still fit', (tester) async {
    await pumpReceipt(
      tester,
      receipt(
        commercialName: 'Abdelkader Benmohamed-Boussouar Ould Hadj',
        planName: 'Pro annuel premium avec mise en avant régionale',
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
