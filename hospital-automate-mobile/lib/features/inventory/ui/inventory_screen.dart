import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/page_header.dart';
import '../../patient/record_loader.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../data/inventory_repository.dart';
import 'inventory_item_form.dart';
import 'inventory_movements.dart';
import 'inventory_purchases.dart';
import 'inventory_requisitions.dart';
import 'inventory_stock.dart';
import 'inventory_suppliers.dart';

enum _Tab { stock, suppliers, purchases, requisitions, movements }

/// `/inventory` (web Inventory.jsx): stock, suppliers, purchase orders,
/// requisitions, and issues & returns. The store roles change stock and
/// suppliers; others read them.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<Medicine>> _items = RecordLoader(
    _services.pharmacy.medicines,
  );
  late final RecordLoader<List<Supplier>> _suppliers = RecordLoader(
    () =>
        _services.inventory.suppliers(_services.session.activeHospitalId ?? 0),
  );
  late final RecordLoader<List<PurchaseOrder>> _purchases = RecordLoader(
    () =>
        _services.inventory.purchases(_services.session.activeHospitalId ?? 0),
  );
  late final RecordLoader<List<Requisition>> _requisitions = RecordLoader(
    () => _services.inventory.requisitions(
      _services.session.activeHospitalId ?? 0,
    ),
  );
  late final bool _canEdit = storeRoles.contains(
    _services.session.state.activeRole,
  );
  late final bool _canEditItems = itemEditorRoles.contains(
    _services.session.state.activeRole,
  );
  _Tab _tab = _Tab.stock;

  @override
  void initState() {
    super.initState();
    _items.load();
    _suppliers.load();
    _purchases.load();
    _requisitions.load();
  }

  @override
  void dispose() {
    _items.dispose();
    _suppliers.dispose();
    _purchases.dispose();
    _requisitions.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final saved = await showItemForm(
      context,
      suppliers: _suppliers.data ?? const [],
    );
    if (saved != true || !mounted) return;
    setState(() => _tab = _Tab.stock);
    await _items.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = _services.session.state.activeHospital?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.navInventory, description: t.invIntro(hospital)),
        const SizedBox(height: AppSpacing.x3),
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            HmsButton(
              key: const ValueKey('inv-history'),
              label: t.invHistoryTitle,
              icon: LucideIcons.history,
              variant: HmsButtonVariant.secondary,
              onPressed: () => showStockHistory(context),
            ),
            if (_canEditItems)
              HmsButton(
                key: const ValueKey('inv-add-item'),
                label: t.poAddItem,
                icon: LucideIcons.plus,
                onPressed: _addItem,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        ListenableBuilder(
          listenable: Listenable.merge([_suppliers, _purchases, _requisitions]),
          builder: (context, _) => Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: [
              ChoiceChip(
                label: Text(t.invTabStock),
                selected: _tab == _Tab.stock,
                onSelected: (_) => setState(() => _tab = _Tab.stock),
              ),
              ChoiceChip(
                label: Text(
                  t.invTabSuppliers('${_suppliers.data?.length ?? 0}'),
                ),
                selected: _tab == _Tab.suppliers,
                onSelected: (_) => setState(() => _tab = _Tab.suppliers),
              ),
              ChoiceChip(
                label: Text(t.poTab('${_purchases.data?.length ?? 0}')),
                selected: _tab == _Tab.purchases,
                onSelected: (_) => setState(() => _tab = _Tab.purchases),
              ),
              ChoiceChip(
                label: Text(t.reqTab),
                selected: _tab == _Tab.requisitions,
                onSelected: (_) => setState(() => _tab = _Tab.requisitions),
              ),
              ChoiceChip(
                label: Text(t.mvTab),
                selected: _tab == _Tab.movements,
                onSelected: (_) => setState(() => _tab = _Tab.movements),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        switch (_tab) {
          _Tab.stock => ListenableBuilder(
            listenable: _suppliers,
            builder: (context, _) => StockPanel(
              loader: _items,
              suppliers: _suppliers.data ?? const [],
              canAdjust: _canEdit,
              canEditItems: _canEditItems,
            ),
          ),
          _Tab.suppliers => SuppliersPanel(
            loader: _suppliers,
            canEdit: _canEdit,
          ),
          _Tab.purchases => ListenableBuilder(
            listenable: Listenable.merge([_suppliers, _items]),
            builder: (context, _) => PurchasesPanel(
              loader: _purchases,
              suppliers: _suppliers.data ?? const [],
              medicines: _items.data ?? const [],
              canEdit: _canEdit,
              canCancel: approverRoles.contains(
                _services.session.state.activeRole,
              ),
              onStockChanged: _items.load,
            ),
          ),
          _Tab.requisitions => ListenableBuilder(
            listenable: Listenable.merge([_suppliers, _items]),
            builder: (context, _) => RequisitionsPanel(
              loader: _requisitions,
              medicines: _items.data ?? const [],
              suppliers: _suppliers.data ?? const [],
              canRaise: requesterRoles.contains(
                _services.session.state.activeRole,
              ),
              canApprove: approverRoles.contains(
                _services.session.state.activeRole,
              ),
              canOrder: _canEdit,
              onOrdered: _purchases.load,
            ),
          ),
          _Tab.movements => ListenableBuilder(
            listenable: _items,
            builder: (context, _) => MovementsPanel(
              medicines: _items.data ?? const [],
              canEdit: _canEdit,
              onStockChanged: _items.load,
            ),
          ),
        },
      ],
    );
  }
}
