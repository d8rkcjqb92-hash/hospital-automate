import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/inventory/data/inventory_repository.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';
import 'package:hms_mobile/shared/widgets/hms_button.dart';

import '../../support/test_app.dart';

// /inventory purchase orders, web parity (PurchaseOrdersPanel.jsx).
// Synthetic data only.

const items = [
  Medicine(id: 1, name: 'Synthetic Paracetamol', quantity: 50, unit: 'Strip'),
];

const supplier = Supplier(id: 7, name: 'Synthetic Pharma Traders');

const ordered = PurchaseOrder(
  id: 30,
  reference: 'SYN-PO-1',
  status: 'Ordered',
  supplierName: 'Synthetic Pharma Traders',
  lines: [
    PurchaseLine(
      id: 301,
      medicineName: 'Synthetic Paracetamol',
      quantityOrdered: 10,
      lineTotal: 250,
    ),
  ],
);

Future<FakeInventoryRepository> openPurchases(
  WidgetTester tester, {
  String role = 'Inventory Staff',
  List<PurchaseOrder> orders = const [ordered],
  Size size = phoneSize,
}) async {
  final repo = FakeInventoryRepository(
    suppliers: const [supplier],
    purchases: orders,
  );
  await pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      pharmacy: FakePharmacyRepository(stock: items),
      inventory: repo,
    ),
    size: size,
    location: '/inventory',
  );
  await tapVisible(tester, find.text('Purchase orders (${orders.length})'));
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
  testWidgets('the store raises an order once it has a reference and lines', (
    tester,
  ) async {
    final repo = await openPurchases(tester, orders: const []);
    expect(find.text('No purchase orders yet'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('po-new')));
    await tapVisible(tester, find.byKey(const ValueKey('po-save')));
    expect(
      find.text(
        'Choose a supplier, enter a reference and add at least one item.',
      ),
      findsOneWidget,
    );

    await typeInto(tester, 'po-reference', 'SYN-PO-9');
    await tapVisible(tester, find.byKey(const ValueKey('po-item-0')));
    await tester.tap(find.text('Synthetic Paracetamol').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('po-save')));
    expect(
      find.text('Every item needs a quantity above 0 and a unit cost.'),
      findsOneWidget,
    );

    await typeInto(tester, 'po-qty-0', '20');
    await typeInto(tester, 'po-cost-0', '12.5');
    await tapVisible(tester, find.byKey(const ValueKey('po-save')));

    final draft = repo.createdPurchases.single;
    expect(draft.supplierId, 7);
    expect(draft.reference, 'SYN-PO-9');
    expect(draft.lines.single, (medicineId: 1, quantity: 20, unitCost: 12.5));
    expect(draft.toJson(1)['status'], 'Ordered');
    expect(find.text('Purchase order SYN-PO-9 raised.'), findsOneWidget);
  });

  testWidgets('goods are received, but not more than is still due', (
    tester,
  ) async {
    final repo = await openPurchases(tester);
    expect(find.text('Synthetic Paracetamol 0/10'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('po-receive-30')));
    await tapVisible(tester, find.byKey(const ValueKey('grn-save')));
    expect(
      find.text("Enter the supplier's invoice or delivery note number."),
      findsOneWidget,
    );

    await typeInto(tester, 'grn-reference', 'SYN-INV-5');
    await typeInto(tester, 'grn-qty-0', '12');
    await tapVisible(tester, find.byKey(const ValueKey('grn-save')));
    expect(
      find.text('Synthetic Paracetamol: only 10 still to receive.'),
      findsOneWidget,
    );
    expect(repo.receipts, isEmpty);

    await typeInto(tester, 'grn-qty-0', '4');
    await tapVisible(tester, find.byKey(const ValueKey('grn-save')));

    final receipt = repo.receipts.single;
    expect(receipt.id, 30);
    expect(receipt.receipt.reference, 'SYN-INV-5');
    expect(receipt.receipt.lines.single.purchaseItemId, 301);
    expect(receipt.receipt.lines.single.quantity, 4);
    expect(
      find.text('Goods received against SYN-PO-1. Stock updated.'),
      findsOneWidget,
    );
  });

  testWidgets('only approvers cancel, and only with a reason', (tester) async {
    await openPurchases(tester);
    expect(find.byKey(const ValueKey('po-cancel-30')), findsNothing);

    final repo = await openPurchases(tester, role: 'Admin');
    await tapVisible(tester, find.byKey(const ValueKey('po-cancel-30')));
    final confirm = find.byKey(const ValueKey('po-cancel-confirm'));
    expect(tester.widget<HmsButton>(confirm).onPressed, isNull);

    await typeInto(tester, 'po-cancel-reason', 'Synthetic duplicate');
    await tapVisible(tester, confirm);
    expect(repo.cancellations.single, (id: 30, reason: 'Synthetic duplicate'));
    expect(find.text('Purchase order SYN-PO-1 cancelled.'), findsOneWidget);
  });

  testWidgets('pharmacy staff see orders but do not raise or receive', (
    tester,
  ) async {
    await openPurchases(tester, role: 'Pharmacist');
    expect(find.text('SYN-PO-1'), findsOneWidget);
    expect(find.byKey(const ValueKey('po-new')), findsNothing);
    expect(find.byKey(const ValueKey('po-receive-30')), findsNothing);
  });

  testWidgets('orders and their forms lay out at the standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openPurchases(tester, role: 'Admin', size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('po-receive-30')));
      expect(tester.takeException(), isNull, reason: 'grn $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
      await tapVisible(tester, find.byKey(const ValueKey('po-new')));
      expect(tester.takeException(), isNull, reason: 'po $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
