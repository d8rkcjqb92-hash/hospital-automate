import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/billing/data/billing_extras.dart';

import '../../support/test_app.dart';
import '../laboratory/lab_logic_test.dart' show roleSession;
import 'billing_screens_test.dart' show billingStaff, billingStats, openInvoice;

// Billing "Unbilled work" and "Price list" cards (web UnbilledWork.jsx,
// PriceList.jsx). Synthetic data only.

SessionState manager() => roleSession('Hospital Manager', {
  'Dashboard.View',
  'Billing.View',
  'Billing.Add',
  'Billing.Edit',
});

const unpricedLab = UnbilledWork(
  kind: 'laboratory',
  id: 71,
  service: 'Synthetic Lipid Profile',
  priced: false,
  date: '2026-11-20',
);

const pricedConsult = UnbilledWork(
  kind: 'consultation',
  id: 72,
  service: 'Synthetic OPD consultation',
  priced: true,
  date: '2026-11-21',
);

const cancelledXray = UnbilledWork(
  kind: 'imaging',
  id: 73,
  service: 'Synthetic X-ray Chest',
  priced: true,
  date: '2026-11-22',
  source: 'cancelled',
  cancelledInvoice: 'INV/SYN/9',
  cancelReason: 'Synthetic duplicate',
);

const opdPrice = PriceEntry(
  id: 81,
  name: 'Synthetic OPD consultation',
  category: 'consultation',
  code: 'CON-OPD',
  appliesTo: 'OPD',
  unitPrice: 300,
  taxRate: 0,
);

Future<FakeBillingExtrasRepository> openBilling(
  WidgetTester tester, {
  SessionState? session,
  List<UnbilledWork> unbilled = const [
    unpricedLab,
    pricedConsult,
    cancelledXray,
  ],
  Size size = phoneSize,
}) async {
  final extras = FakeBillingExtrasRepository(
    prices: const [opdPrice],
    unbilled: unbilled,
  );
  await pumpApp(
    tester,
    testServices(
      session: session ?? manager(),
      billing: FakeBillingRepository(invoices: [openInvoice()]),
      dashboard: FakeDashboardRepository(stats: billingStats),
      billingExtras: extras,
    ),
    size: size,
    location: '/billing',
  );
  return extras;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('unbilled work is hidden when there is none', (tester) async {
    await openBilling(tester, unbilled: const []);
    expect(find.byKey(const ValueKey('unbilled-card')), findsNothing);
  });

  testWidgets('a manager bills priced work after confirming', (tester) async {
    final extras = await openBilling(tester);
    expect(find.text('Unbilled work (3)'), findsOneWidget);
    expect(find.text('Add a price first'), findsOneWidget);
    expect(
      find.text('On cancelled bill INV/SYN/9: Synthetic duplicate'),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const ValueKey('unbilled-bill-all')));
    expect(find.text('Bill 1 services?'), findsOneWidget);
    await tapVisible(tester, find.text('Bill them'));

    expect(extras.charges.single.items, isNull);
    expect(find.text('1 services billed.'), findsOneWidget);
    expect(find.text('Unbilled work (2)'), findsOneWidget);
  });

  testWidgets('a charge from a cancelled bill is billed only when picked', (
    tester,
  ) async {
    final extras = await openBilling(tester);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('unbilled-bill-imaging-73')),
    );
    expect(
      find.text(
        'It was on bill INV/SYN/9, cancelled because: Synthetic duplicate',
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Bill it'));
    expect(extras.charges.single.items, [(kind: 'imaging', id: 73)]);
  });

  testWidgets('billing staff see unbilled work and prices but change neither', (
    tester,
  ) async {
    await openBilling(tester, session: billingStaff());
    expect(find.text('Unbilled work (3)'), findsOneWidget);
    expect(find.byKey(const ValueKey('unbilled-bill-all')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('price-toggle')));
    expect(find.text('Synthetic OPD consultation (CON-OPD)'), findsOneWidget);
    expect(find.byKey(const ValueKey('price-add')), findsNothing);
    expect(find.byKey(const ValueKey('price-retire-81')), findsNothing);
  });

  testWidgets('a price needs a code, a name and an amount', (tester) async {
    final extras = await openBilling(tester);

    await tapVisible(tester, find.byKey(const ValueKey('price-toggle')));
    expect(find.textContaining('Consultation · OPD · GST 0%'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('price-add')));
    await tapVisible(tester, find.byKey(const ValueKey('price-save')));
    expect(
      find.text('Give a code, a name and a price above ₹0.'),
      findsOneWidget,
    );

    await typeInto(tester, 'price-code', 'LAB-LIPID');
    await typeInto(tester, 'price-name', 'Synthetic Lipid Profile');
    await typeInto(tester, 'price-amount', '450');
    await typeInto(tester, 'price-gst', '120');
    await tapVisible(tester, find.byKey(const ValueKey('price-save')));
    expect(find.text('GST must be between 0 and 100.'), findsOneWidget);

    await typeInto(tester, 'price-gst', '5');
    await tapVisible(tester, find.byKey(const ValueKey('price-save')));
    final json = extras.addedPrices.single.toJson(1);
    expect(
      (json['category'], json['code'], json['unit_price'], json['tax_rate']),
      ('consultation', 'LAB-LIPID', '450.00', '5.00'),
    );
    expect(find.text('Price added.'), findsOneWidget);
  });

  testWidgets('a price is retired after confirming', (tester) async {
    final extras = await openBilling(tester);

    await tapVisible(tester, find.byKey(const ValueKey('price-toggle')));
    await tapVisible(tester, find.byKey(const ValueKey('price-retire-81')));
    expect(
      find.text('Stop charging Synthetic OPD consultation?'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Retire price'));
    expect(extras.retiredPrices, [81]);
    expect(find.text('Price retired.'), findsOneWidget);
  });

  testWidgets('both cards lay out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openBilling(tester, size: size);
      await tapVisible(tester, find.byKey(const ValueKey('price-toggle')));
      expect(tester.takeException(), isNull, reason: 'cards $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('price-add')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
