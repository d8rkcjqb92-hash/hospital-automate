import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/inventory/data/inventory_repository.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';

import '../../support/test_app.dart';

// /inventory items: add, edit, delete, view, history and filters, web
// parity (src/pages/Inventory.jsx). Synthetic data only.

final items = [
  Medicine(
    id: 1,
    name: 'Synthetic Paracetamol',
    quantity: 50,
    reorderLevel: 10,
    unit: 'Strip',
    category: 'General',
    batch: 'SYN-B1',
    price: 12,
    supplierId: 7,
    supplierName: 'Synthetic Pharma Traders',
    expiryDate: DateTime(2027, 3),
  ),
  const Medicine(
    id: 2,
    name: 'Synthetic Gauze',
    quantity: 5,
    reorderLevel: 10,
    unit: 'Roll',
    category: 'Surgical',
  ),
];

const supplier = Supplier(id: 7, name: 'Synthetic Pharma Traders');

const ledger = StockTransaction(
  id: 3,
  type: 'IN',
  quantity: 20,
  medicineName: 'Synthetic Paracetamol',
  reason: 'Synthetic receipt',
  reference: 'SYN-INV-1',
);

Future<FakeInventoryRepository> openStock(
  WidgetTester tester, {
  String role = 'Inventory Staff',
  Size size = phoneSize,
}) async {
  final repo = FakeInventoryRepository(
    suppliers: const [supplier],
    history: const [ledger],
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

void main() {
  testWidgets('a new item needs a name, category and quantity', (tester) async {
    final repo = await openStock(tester);

    await tapVisible(tester, find.byKey(const ValueKey('inv-add-item')));
    await tapVisible(tester, find.byKey(const ValueKey('item-save')));
    expect(find.text('Enter the item name.'), findsOneWidget);

    await typeInto(tester, 'item-name', 'Synthetic Bandage');
    await tapVisible(tester, find.byKey(const ValueKey('item-save')));
    expect(find.text('Choose a category.'), findsOneWidget);

    await choose(tester, 'item-category', 'Surgical');
    await tapVisible(tester, find.byKey(const ValueKey('item-save')));
    expect(find.text('Enter the quantity in stock.'), findsOneWidget);

    await typeInto(tester, 'item-qty', '30');
    await typeInto(tester, 'item-reorder', '8');
    await choose(tester, 'item-supplier', 'Synthetic Pharma Traders');
    await tapVisible(tester, find.byKey(const ValueKey('item-save')));

    final saved = repo.savedItems.single;
    expect(saved.id, isNull);
    final json = saved.draft.toJson();
    expect(json['name'], 'Synthetic Bandage');
    expect(json['category'], 'Surgical');
    expect(json['quantity'], 30);
    expect(json['reorder_level'], 8);
    expect(json['supplier'], 7);
    expect(json['unit'], 'Unit', reason: 'web default when blank');
  });

  testWidgets('editing keeps the batch and price and the usual supplier', (
    tester,
  ) async {
    final repo = await openStock(tester, role: 'Pharmacist');
    expect(find.byKey(const ValueKey('stock-adjust-1')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('stock-edit-1')));
    expect(find.text('Edit Synthetic Paracetamol'), findsOneWidget);
    expect(find.text('Expiry (month): 03/2027'), findsOneWidget);
    await typeInto(tester, 'item-qty', '45');
    await tapVisible(tester, find.byKey(const ValueKey('item-save')));

    final saved = repo.savedItems.single;
    expect(saved.id, 1);
    final json = saved.draft.toJson();
    expect(
      (json['quantity'], json['batch'], json['price'], json['supplier']),
      (45, 'SYN-B1', 12.0, 7),
    );
    expect(json['expiry_date'], '2027-03-01');
  });

  testWidgets('an item is deleted only after confirming', (tester) async {
    final repo = await openStock(tester);

    await tapVisible(tester, find.byKey(const ValueKey('stock-delete-2')));
    expect(
      find.text('Are you sure you want to delete this medicine?'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Cancel').last);
    expect(repo.deletedItems, isEmpty);

    await tapVisible(tester, find.byKey(const ValueKey('stock-delete-2')));
    await tapVisible(tester, find.text('Delete').last);
    expect(repo.deletedItems, [2]);
  });

  testWidgets('details and stock history open for any reader', (tester) async {
    await openStock(tester, role: 'Nurse');
    expect(find.byKey(const ValueKey('inv-add-item')), findsNothing);
    expect(find.byKey(const ValueKey('stock-edit-1')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('stock-view-1')));
    expect(find.text('Inventory item'), findsOneWidget);
    expect(find.text('SYN-B1'), findsOneWidget);
    expect(find.text('03/2027'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('item-view-close')));

    await tapVisible(tester, find.byKey(const ValueKey('inv-history')));
    expect(find.text('IN 20'), findsOneWidget);
    expect(find.textContaining('Synthetic receipt'), findsOneWidget);
  });

  testWidgets('category and stock level filters narrow the list', (
    tester,
  ) async {
    await openStock(tester);
    expect(find.text('2 of 2 items'), findsOneWidget);

    await choose(tester, 'inv-category', 'Surgical');
    expect(find.text('Synthetic Gauze'), findsOneWidget);
    expect(find.text('Synthetic Paracetamol'), findsNothing);

    await choose(tester, 'inv-category', 'All Categories');
    await choose(tester, 'inv-level-all', 'In Stock');
    expect(find.text('1 of 2 items'), findsOneWidget);
    expect(find.text('Synthetic Paracetamol'), findsOneWidget);
  });

  testWidgets('the item form and history lay out at the standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openStock(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'stock $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('stock-edit-1')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
      await tapVisible(tester, find.byKey(const ValueKey('inv-history')));
      expect(tester.takeException(), isNull, reason: 'history $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('history-close')));
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
