import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/inventory/data/inventory_repository.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';

import '../../support/test_app.dart';

// /inventory, web parity (src/pages/Inventory.jsx). Synthetic data only.

const items = [
  Medicine(
    id: 1,
    name: 'Synthetic Paracetamol',
    quantity: 50,
    reorderLevel: 10,
    unit: 'Strip',
    category: 'Tablet',
  ),
  Medicine(
    id: 2,
    name: 'Synthetic Amoxicillin',
    quantity: 5,
    reorderLevel: 10,
    unit: 'Strip',
  ),
  Medicine(id: 3, name: 'Synthetic Cough Syrup', quantity: 0, unit: 'Bottle'),
];

const supplier = Supplier(
  id: 7,
  name: 'Synthetic Pharma Traders',
  contactPerson: 'Synthetic Contact',
  phone: '9000000777',
);

Future<FakeInventoryRepository> openInventory(
  WidgetTester tester, {
  String role = 'Inventory Staff',
  Size size = phoneSize,
}) async {
  final repo = FakeInventoryRepository(suppliers: const [supplier]);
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
  testWidgets('stock tiles count items; low stock and search narrow the list', (
    tester,
  ) async {
    await openInventory(tester);

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('inv-tile-low')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.byKey(const ValueKey('inv-tile-low')));
    expect(find.text('Synthetic Amoxicillin'), findsOneWidget);
    expect(find.text('Synthetic Paracetamol'), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('inv-tile-items')));
    await typeInto(tester, 'inv-search', 'cough');
    expect(find.text('Synthetic Cough Syrup'), findsOneWidget);
    expect(find.text('Synthetic Amoxicillin'), findsNothing);
  });

  testWidgets('the store removes stock, but not more than there is', (
    tester,
  ) async {
    final repo = await openInventory(tester);

    await tapVisible(tester, find.byKey(const ValueKey('stock-adjust-2')));
    await tapVisible(tester, find.byKey(const ValueKey('adjust-type')));
    await tester.tap(find.text('Remove stock').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'adjust-qty', '6');
    await tapVisible(tester, find.byKey(const ValueKey('adjust-save')));
    expect(find.text('Only 5 Strip available.'), findsOneWidget);
    expect(repo.adjustments, isEmpty);

    await typeInto(tester, 'adjust-qty', '3');
    await typeInto(tester, 'adjust-reason', 'Synthetic breakage');
    await tapVisible(tester, find.byKey(const ValueKey('adjust-save')));

    expect(repo.adjustments.single, (
      medicine: 2,
      add: false,
      quantity: 3,
      reason: 'Synthetic breakage',
    ));
    expect(
      find.text('Synthetic Amoxicillin stock updated successfully.'),
      findsOneWidget,
    );
  });

  testWidgets('pharmacy staff read the store but do not change it', (
    tester,
  ) async {
    await openInventory(tester, role: 'Pharmacist');

    expect(find.text('Synthetic Paracetamol'), findsOneWidget);
    expect(find.byKey(const ValueKey('stock-adjust-1')), findsNothing);
    await tapVisible(tester, find.text('Suppliers (1)'));
    expect(find.byKey(const ValueKey('supplier-add')), findsNothing);
  });

  testWidgets('suppliers are added (name required) and edited', (tester) async {
    final repo = await openInventory(tester);

    await tapVisible(tester, find.text('Suppliers (1)'));
    expect(find.text('Synthetic Pharma Traders'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('supplier-add')));
    await tapVisible(tester, find.byKey(const ValueKey('supplier-save')));
    expect(find.text('Enter the supplier\'s name.'), findsOneWidget);

    await typeInto(tester, 'supplier-name', 'Synthetic Med Supplies');
    await tapVisible(tester, find.byKey(const ValueKey('supplier-save')));
    expect(repo.savedSuppliers.single.id, isNull);
    expect(find.text('Supplier added.'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('supplier-edit-7')));
    await tapVisible(tester, find.byKey(const ValueKey('supplier-active')));
    await tapVisible(tester, find.byKey(const ValueKey('supplier-save')));
    expect(repo.savedSuppliers.last.id, 7);
    expect(repo.savedSuppliers.last.draft.isActive, isFalse);
    expect(find.text('Supplier updated.'), findsOneWidget);
  });

  testWidgets('the stock and suppliers views lay out at the standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openInventory(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'stock $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('stock-adjust-1')));
      expect(tester.takeException(), isNull, reason: 'adjust $size ×$scale');
      await tapVisible(tester, find.text('Cancel'));
      await tapVisible(tester, find.text('Suppliers (1)'));
      expect(find.text('Synthetic Pharma Traders'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'suppliers $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
