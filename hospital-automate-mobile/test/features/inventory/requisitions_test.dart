import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';
import 'package:hms_mobile/features/inventory/data/inventory_repository.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';
import 'package:hms_mobile/shared/widgets/hms_button.dart';

import '../../support/test_app.dart';

// /inventory requisitions, web parity (RequisitionsPanel.jsx).
// Synthetic data only.

const items = [
  Medicine(id: 1, name: 'Synthetic Paracetamol', quantity: 50, unit: 'Strip'),
  Medicine(id: 2, name: 'Synthetic Gauze', quantity: 8, unit: 'Roll'),
];

const supplier = Supplier(id: 7, name: 'Synthetic Pharma Traders');

const lines = [
  RequisitionLine(id: 81, medicineName: 'Synthetic Paracetamol', quantity: 40),
  RequisitionLine(id: 82, medicineName: 'Synthetic Gauze', quantity: 10),
];

const submitted = Requisition(
  id: 60,
  reference: 'SYN-REQ-1',
  status: 'Submitted',
  requestedByName: 'Synthetic Pharmacist',
  lines: lines,
);

const approved = Requisition(
  id: 61,
  reference: 'SYN-REQ-2',
  status: 'Approved',
  departmentName: 'Synthetic Ward',
  lines: lines,
);

Future<FakeInventoryRepository> openRequisitions(
  WidgetTester tester, {
  String role = 'Inventory Staff',
  List<Requisition> rows = const [submitted, approved],
  Size size = phoneSize,
}) async {
  final repo = FakeInventoryRepository(
    suppliers: const [supplier],
    requisitions: rows,
  );
  await pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      pharmacy: FakePharmacyRepository(stock: items),
      hospital: FakeHospitalRepository(
        departmentList: const [Department(id: 4, name: 'Synthetic Ward')],
      ),
      inventory: repo,
    ),
    size: size,
    location: '/inventory',
  );
  await tapVisible(tester, find.text('Requisitions'));
  return repo;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String key, String option) async {
  await tapVisible(tester, find.byKey(ValueKey(key)));
  await tester.tap(find.text(option).last);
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

VoidCallback? pressHandler(WidgetTester tester, String key) =>
    tester.widget<HmsButton>(find.byKey(ValueKey(key))).onPressed;

void main() {
  testWidgets('pharmacy raises a requisition with items and a department', (
    tester,
  ) async {
    final repo = await openRequisitions(tester, role: 'Pharmacist');
    expect(find.byKey(const ValueKey('req-approve-60')), findsNothing);
    expect(find.byKey(const ValueKey('req-order-61')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('req-new')));
    await tapVisible(tester, find.byKey(const ValueKey('req-save')));
    expect(find.text('Add at least one item with a quantity.'), findsOneWidget);

    await choose(tester, 'req-department', 'Synthetic Ward');
    await choose(tester, 'req-item-0', 'Synthetic Gauze');
    await typeInto(tester, 'req-qty-0', '12');
    await typeInto(tester, 'req-reason', 'Synthetic ward stock');
    await tapVisible(tester, find.byKey(const ValueKey('req-save')));

    final draft = repo.raised.single;
    expect(draft.departmentId, 4);
    expect(draft.reason, 'Synthetic ward stock');
    expect(draft.lines.single, (medicineId: 2, quantity: 12));
    expect(find.text('Requisition raised for approval.'), findsOneWidget);
  });

  testWidgets('an approver approves, or rejects with a reason', (tester) async {
    final repo = await openRequisitions(tester, role: 'Admin');
    expect(
      find.text('Store · Requested by Synthetic Pharmacist'),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const ValueKey('req-approve-60')));
    expect(repo.decisions.single, (id: 60, approve: true, note: ''));
    expect(find.text('Requisition approved.'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('req-reject-60')));
    expect(pressHandler(tester, 'req-reject-confirm'), isNull);
    await typeInto(tester, 'req-reject-reason', 'Synthetic overstock');
    await tapVisible(tester, find.byKey(const ValueKey('req-reject-confirm')));
    expect(repo.decisions.last, (
      id: 60,
      approve: false,
      note: 'Synthetic overstock',
    ));
    expect(find.text('Requisition rejected.'), findsOneWidget);
  });

  testWidgets('the store orders directly once supplier and costs are set', (
    tester,
  ) async {
    final repo = await openRequisitions(tester);
    expect(find.byKey(const ValueKey('req-approve-60')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('req-order-61')));
    expect(pressHandler(tester, 'req-place-order'), isNull);
    await choose(tester, 'req-supplier', 'Synthetic Pharma Traders');
    await typeInto(tester, 'req-cost-81', '2.5');
    expect(pressHandler(tester, 'req-place-order'), isNull);
    await typeInto(tester, 'req-cost-82', '30');
    await tapVisible(tester, find.byKey(const ValueKey('req-place-order')));

    final order = repo.requisitionOrders.single;
    expect((order.id, order.supplier), (61, 7));
    expect(order.costs, {81: 2.5, 82: 30.0});
    expect(find.text('Purchase order placed.'), findsOneWidget);
  });

  testWidgets('a recorded quotation can then be accepted', (tester) async {
    final repo = await openRequisitions(tester);

    await tapVisible(tester, find.byKey(const ValueKey('req-order-61')));
    await tapVisible(tester, find.byKey(const ValueKey('req-mode-quote')));
    await choose(tester, 'req-supplier', 'Synthetic Pharma Traders');
    await typeInto(tester, 'req-quote-ref', 'SYN-Q-1');
    await typeInto(tester, 'req-cost-81', '2');
    await typeInto(tester, 'req-cost-82', '28');
    await tapVisible(tester, find.byKey(const ValueKey('req-save-quote')));

    final quote = repo.savedQuotations.single;
    expect(quote.reference, 'SYN-Q-1');
    expect(quote.costs, {81: 2.0, 82: 28.0});
    expect(quote.toJson()['requisition'], 61);
    expect(pressHandler(tester, 'req-save-quote'), isNull, reason: 'reset');

    await tapVisible(tester, find.byKey(const ValueKey('quote-accept-701')));
    expect(repo.acceptedQuotations, [701]);
    expect(
      find.text('Quotation accepted; purchase order placed.'),
      findsOneWidget,
    );
  });

  testWidgets('requisitions and their forms lay out at the standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openRequisitions(tester, role: 'Admin', size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('req-new')));
      expect(tester.takeException(), isNull, reason: 'new $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
      await tapVisible(tester, find.byKey(const ValueKey('req-order-61')));
      await tapVisible(tester, find.byKey(const ValueKey('req-mode-quote')));
      expect(tester.takeException(), isNull, reason: 'order $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('req-order-close')));
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
