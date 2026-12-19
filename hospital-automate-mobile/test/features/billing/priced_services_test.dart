import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/billing/data/billing_extras.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';

import '../../support/test_app.dart';
import '../laboratory/lab_screens_test.dart' show tapVisible, textFieldIn;
import 'billing_screens_test.dart' show billingStaff, billingStats, pickPatient;

// New invoice: services from the price list (web PricedServicePicker.jsx).
// Synthetic data only.

const patient = PatientSummary(id: 41, name: 'Test Patient Bill');

const prices = [
  PriceEntry(id: 1, name: 'Synthetic OPD', category: 'consultation'),
  PriceEntry(id: 2, name: 'Synthetic Lipid', category: 'laboratory'),
  PriceEntry(id: 3, name: 'Synthetic ICU day', category: 'bed'),
  PriceEntry(
    id: 4,
    name: 'Synthetic Dressing',
    category: 'procedure',
    unitPrice: 450,
    taxRate: 5,
  ),
];

Future<FakeBillingRepository> openNewInvoice(
  WidgetTester tester, {
  Size size = phoneSize,
}) async {
  final repo = FakeBillingRepository(patients: const [patient]);
  await pumpApp(
    tester,
    testServices(
      session: billingStaff(),
      billing: repo,
      dashboard: FakeDashboardRepository(stats: billingStats),
      billingExtras: FakeBillingExtrasRepository(prices: prices),
    ),
    size: size,
    location: '/billing/new',
  );
  return repo;
}

Future<void> pickService(WidgetTester tester, String name, String qty) async {
  await tapVisible(tester, find.byKey(const ValueKey('ps-service')));
  await tester.tap(find.textContaining(name).last);
  await tester.pumpAndSettle();
  final field = find.descendant(
    of: find.byKey(const ValueKey('ps-qty')),
    matching: find.byType(EditableText),
  );
  await tester.enterText(field, qty);
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(const ValueKey('ps-add')));
}

void main() {
  testWidgets('automatic charges are not offered; a picked one is sent', (
    tester,
  ) async {
    final repo = await openNewInvoice(tester);
    await pickPatient(tester, 'Te', 'Test Patient Bill');
    await tester.enterText(textFieldIn('line-price-0'), '500');

    await tapVisible(tester, find.byKey(const ValueKey('ps-service')));
    expect(find.textContaining('Synthetic OPD'), findsNothing);
    expect(find.textContaining('Synthetic Lipid'), findsNothing);
    expect(find.textContaining('Synthetic ICU day'), findsNothing);
    await tester.tap(find.textContaining('Synthetic Dressing').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('ps-qty')),
        matching: find.byType(EditableText),
      ),
      '2',
    );
    await tapVisible(tester, find.byKey(const ValueKey('ps-add')));
    expect(find.textContaining('Synthetic Dressing × 2'), findsOneWidget);
    expect(find.textContaining('+ GST 5%'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('invoice-submit')));

    final json = repo.created.single.toJson();
    final items = json['items_data']! as List<Object?>;
    expect(items.length, 2);
    expect(items.last, {'service_price': 4, 'quantity': 2});
  });

  testWidgets('a bill may hold price-list services only, but not nothing', (
    tester,
  ) async {
    final repo = await openNewInvoice(tester);
    await pickPatient(tester, 'Te', 'Test Patient Bill');
    expect(find.byTooltip('Remove item'), findsNothing);

    await pickService(tester, 'Synthetic Dressing', '1');
    await tapVisible(tester, find.byTooltip('Remove item').first);
    await tapVisible(tester, find.byKey(const ValueKey('ps-remove-0')));
    await tapVisible(tester, find.byKey(const Key('invoice-submit')));
    expect(
      find.text('Add a line or a service from the price list.'),
      findsOneWidget,
    );
    expect(repo.created, isEmpty);

    await pickService(tester, 'Synthetic Dressing', '3');
    await tapVisible(tester, find.byKey(const Key('invoice-submit')));
    final draft = repo.created.single;
    expect(draft.lines, isEmpty);
    expect(draft.pricedLines, [(priceId: 4, quantity: 3)]);
  });

  testWidgets('the picker lays out at the standards', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await openNewInvoice(tester);
    await pickService(tester, 'Synthetic Dressing', '2');
    expect(tester.takeException(), isNull);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
