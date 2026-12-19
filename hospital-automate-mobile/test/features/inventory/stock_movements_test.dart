import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';
import 'package:hms_mobile/features/inventory/data/inventory_repository.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';

import '../../support/test_app.dart';

// /inventory issues & returns, web parity (StockMovementsPanel.jsx).
// Synthetic data only.

const items = [
  Medicine(id: 1, name: 'Synthetic Paracetamol', quantity: 50, unit: 'Strip'),
  Medicine(id: 2, name: 'Synthetic Empty Syrup', quantity: 0, unit: 'Bottle'),
];

const issue = StockIssue(
  id: 90,
  quantity: 5,
  departmentName: 'Synthetic Ward',
  medicineName: 'Synthetic Gauze',
  issuedByName: 'Synthetic Storekeeper',
  receivedByName: 'Synthetic Nurse',
);

const plainLine = ReceivedLine(
  id: 41,
  quantityReceived: 10,
  openQuantity: 6,
  receiptReference: 'SYN-INV-1',
  supplierName: 'Synthetic Pharma Traders',
  medicineName: 'Synthetic Paracetamol',
  unitCost: 2.5,
);

const consignmentLine = ReceivedLine(
  id: 42,
  quantityReceived: 20,
  openQuantity: 20,
  receiptReference: 'SYN-INV-2',
  medicineName: 'Synthetic Stent',
  isConsignment: true,
);

Future<FakeInventoryRepository> openMovements(
  WidgetTester tester, {
  String role = 'Inventory Staff',
  Size size = phoneSize,
}) async {
  final repo = FakeInventoryRepository(
    issues: const [issue],
    receivedLines: const [plainLine, consignmentLine],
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
  await tapVisible(tester, find.text('Issues & returns'));
  return repo;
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
  testWidgets('the store issues stock to a department', (tester) async {
    final repo = await openMovements(tester);
    expect(find.text('5 Synthetic Gauze → Synthetic Ward'), findsOneWidget);
    expect(
      find.textContaining('Issued by Synthetic Storekeeper → Synthetic Nurse'),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const ValueKey('issue-save')));
    expect(
      find.text('Choose the department and item and enter a quantity.'),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const ValueKey('issue-department')));
    await tester.tap(find.text('Synthetic Ward').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('issue-item')));
    expect(find.text('Synthetic Empty Syrup · 0'), findsNothing);
    await tester.tap(find.text('Synthetic Paracetamol · 50').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'issue-qty', '8');
    await typeInto(tester, 'issue-received-by', 'Synthetic Nurse');
    await tapVisible(tester, find.byKey(const ValueKey('issue-save')));

    final draft = repo.issued.single;
    expect(
      (draft.departmentId, draft.medicineId, draft.quantity, draft.receivedBy),
      (4, 1, 8, 'Synthetic Nurse'),
    );
    expect(draft.idempotencyKey, startsWith('iss-'));
    expect(find.text('Stock issued.'), findsOneWidget);
  });

  testWidgets('a return needs a reason and stays within what is open', (
    tester,
  ) async {
    final repo = await openMovements(tester);
    expect(
      find.text('SYN-INV-1 · Synthetic Pharma Traders · Open 6 / 10'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('line-settle-41')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('line-return-41')));
    await typeInto(tester, 'line-qty', '7');
    await tapVisible(tester, find.byKey(const ValueKey('line-save')));
    expect(find.text('Enter a quantity from 1 to 6.'), findsOneWidget);

    await typeInto(tester, 'line-qty', '6');
    await tapVisible(tester, find.byKey(const ValueKey('line-save')));
    expect(find.text('Enter the reason for the return.'), findsOneWidget);

    await typeInto(tester, 'line-text', 'Synthetic damaged packs');
    await tapVisible(tester, find.byKey(const ValueKey('line-save')));
    expect(repo.supplierReturns.single, (
      line: 41,
      quantity: 6,
      reason: 'Synthetic damaged packs',
    ));
    expect(find.text('Returned to the supplier.'), findsOneWidget);
  });

  testWidgets('consignment stock is settled as used', (tester) async {
    final repo = await openMovements(tester);

    await tapVisible(tester, find.byKey(const ValueKey('line-settle-42')));
    await typeInto(tester, 'line-qty', '3');
    await typeInto(tester, 'line-text', 'SYN-BILL-3');
    await tapVisible(tester, find.byKey(const ValueKey('line-save')));

    expect(repo.settlements.single, (
      line: 42,
      quantity: 3,
      reference: 'SYN-BILL-3',
    ));
    expect(find.text('Consignment use recorded.'), findsOneWidget);
  });

  testWidgets('pharmacy staff see movements but do not change them', (
    tester,
  ) async {
    await openMovements(tester, role: 'Pharmacist');
    expect(find.text('5 Synthetic Gauze → Synthetic Ward'), findsOneWidget);
    expect(find.byKey(const ValueKey('issue-save')), findsNothing);
    expect(find.byKey(const ValueKey('line-return-41')), findsNothing);
  });

  testWidgets('issues and returns lay out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openMovements(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('line-settle-42')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
