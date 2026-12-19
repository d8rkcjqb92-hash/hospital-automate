import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';

/// The server's Medicine.reorder_level default (web DEFAULT_REORDER_LEVEL).
const defaultReorderLevel = 10;

/// "MM/YYYY", as the web shows an expiry month.
String expiryMonthLabel(DateTime? day) =>
    day == null ? 'N/A' : '${day.month.toString().padLeft(2, '0')}/${day.year}';

String categoryLabel(AppLocalizations t, String category) => switch (category) {
  'Medical Supplies' => t.catMedicalSupplies,
  'Surgical' => t.catSurgical,
  'Equipment' => t.catEquipment,
  'General' => t.catGeneral,
  _ => category,
};

/// Web "Add inventory item" / "Edit {name}". True when saved.
Future<bool?> showItemForm(
  BuildContext context, {
  Medicine? item,
  required List<Supplier> suppliers,
}) {
  final t = context.l10n;
  final form = GlobalKey<_ItemFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: item == null ? t.itemAddTitle : t.itemEditTitle(item.name),
    body: _ItemForm(
      key: form,
      item: item,
      suppliers: suppliers,
      saving: saving,
    ),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<bool>(
        valueListenable: saving,
        builder: (_, busy, _) => HmsButton(
          key: const ValueKey('item-save'),
          label: item == null ? t.poAddItem : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _ItemForm extends StatefulWidget {
  const _ItemForm({
    super.key,
    required this.item,
    required this.suppliers,
    required this.saving,
  });

  final Medicine? item;
  final List<Supplier> suppliers;
  final ValueNotifier<bool> saving;

  @override
  State<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<_ItemForm> {
  late final Medicine? _item = widget.item;
  late final _name = TextEditingController(text: _item?.name);
  late final _salt = TextEditingController(text: _item?.genericName);
  late final _quantity = TextEditingController(
    text: _item == null ? '' : '${_item.quantity}',
  );
  late final _unit = TextEditingController(text: _item?.unit);
  late final _reorder = TextEditingController(
    text: _item == null ? '' : '${_item.reorderLevel ?? defaultReorderLevel}',
  );
  late String? _category = _item?.category;
  late int? _supplierId = _item?.supplierId;
  late DateTime? _expiry = _item?.expiryDate;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _salt, _quantity, _unit, _reorder]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final quantity = int.tryParse(_quantity.text.trim());
    final problem = _name.text.trim().isEmpty
        ? t.itemNeedName
        : (_category ?? '').isEmpty
        ? t.itemNeedCategory
        : quantity == null
        ? t.itemNeedQty
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    final services = AppScope.read(context);
    widget.saving.value = true;
    try {
      await services.inventory.saveItem(
        InventoryItemDraft(
          name: _name.text,
          category: _category!,
          quantity: quantity!,
          genericName: _salt.text,
          unit: _unit.text,
          reorderLevel: int.tryParse(_reorder.text.trim()) ?? 0,
          supplierId: _supplierId,
          expiryMonth: _expiry,
          batch: _item?.batch ?? '',
          price: _item?.price ?? 0,
        ),
        services.session.activeHospitalId ?? 0,
        id: _item?.id,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickExpiry() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 15),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && mounted) {
      setState(() => _expiry = DateTime(picked.year, picked.month));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final category = _category;
    final suppliers = [
      for (final s in widget.suppliers)
        if (s.isActive || s.id == _supplierId) s,
    ];
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        HmsTextField(
          key: const ValueKey('item-name'),
          label: t.itemName,
          controller: _name,
          required: true,
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('item-salt'),
          label: t.itemSalt,
          controller: _salt,
          hint: t.itemSaltHint,
        ),
        gap(),
        DropdownButtonFormField<String>(
          key: const ValueKey('item-category'),
          initialValue: category,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.category} *'),
          hint: Text(t.itemSelectCategory),
          items: [
            for (final c in itemCategories)
              DropdownMenuItem(value: c, child: Text(categoryLabel(t, c))),
            if (category != null &&
                category.isNotEmpty &&
                !itemCategories.contains(category))
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: (v) => setState(() => _category = v),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('item-qty'),
          label: t.itemQtyInStock,
          controller: _quantity,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('item-unit'),
          label: t.itemUnit,
          controller: _unit,
          hint: t.itemUnitHint,
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('item-reorder'),
          label: t.reorderLevel,
          controller: _reorder,
          hint: t.itemReorderHint,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap(),
        DropdownButtonFormField<int?>(
          key: const ValueKey('item-supplier'),
          initialValue: _supplierId,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.itemUsualSupplier),
          items: [
            DropdownMenuItem(value: null, child: Text(t.none)),
            for (final s in suppliers)
              DropdownMenuItem(value: s.id, child: Text(s.name)),
          ],
          onChanged: (v) => setState(() => _supplierId = v),
        ),
        gap(),
        HmsButton(
          key: const ValueKey('item-expiry'),
          label: '${t.itemExpiryMonth}: ${expiryMonthLabel(_expiry)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: _pickExpiry,
        ),
        gap(),
        Text(t.itemLedgerNote, style: AppTypography.small()),
      ],
    );
  }
}

/// Web "Inventory item" view.
Future<void> showItemDetails(BuildContext context, Medicine item) {
  final t = context.l10n;
  final rows = [
    (t.invInStock, '${item.quantity} ${item.unit ?? ''}'.trim()),
    (t.reorderLevel, '${item.reorderLevel ?? defaultReorderLevel}'),
    (t.itemUsualSupplier, item.supplierName ?? '—'),
    (t.itemSalt, (item.genericName ?? '').isEmpty ? '—' : item.genericName!),
    (t.category, categoryLabel(t, item.category ?? 'General')),
    (t.batch, (item.batch ?? '').isEmpty ? '—' : item.batch!),
    (t.expiryDate, expiryMonthLabel(item.expiryDate)),
    (t.itemId, '${item.id}'),
  ];
  return showHmsModal<void>(
    context,
    title: t.itemViewTitle,
    description: item.name,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.x2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(label, style: AppTypography.small())),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Text(
                    value,
                    style: AppTypography.body(weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
    actions: (dialogContext) => [
      HmsButton(
        key: const ValueKey('item-view-close'),
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ],
  );
}

/// Web "Stock history": the hospital's stock ledger.
Future<void> showStockHistory(BuildContext context) {
  final t = context.l10n;
  final hospital =
      AppScope.read(context).session.state.activeHospital?.name ?? '';
  return showHmsModal<void>(
    context,
    title: t.invHistoryTitle,
    description: hospital,
    body: const _StockHistory(),
    actions: (dialogContext) => [
      HmsButton(
        key: const ValueKey('history-close'),
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ],
  );
}

/// Owns its loader, so it lives exactly as long as the sheet.
class _StockHistory extends StatefulWidget {
  const _StockHistory();

  @override
  State<_StockHistory> createState() => _StockHistoryState();
}

class _StockHistoryState extends State<_StockHistory> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<StockTransaction>> _loader = RecordLoader(
    () => _services.inventory.stockHistory(
      _services.session.activeHospitalId ?? 0,
    ),
  );

  @override
  void initState() {
    super.initState();
    _loader.load();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return RecordSection<List<StockTransaction>>(
      loader: _loader,
      builder: (context, rows) => HmsCard(
        child: rows.isEmpty
            ? HmsEmptyState(compact: true, title: t.invHistoryNone)
            : HmsDividedColumn(
                children: [for (final tx in rows) _historyRow(t, tx)],
              ),
      ),
    );
  }
}

Widget _historyRow(AppLocalizations t, StockTransaction tx) => Padding(
  padding: AppSpacing.cardRow,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: AppSpacing.x2,
        runSpacing: AppSpacing.x1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            tx.medicineName.isEmpty ? t.invHistoryUnknown : tx.medicineName,
            style: AppTypography.body(weight: FontWeight.w600),
          ),
          StatusBadge(
            status: switch (tx.type) {
              'IN' => 'Received',
              'OUT' => 'Dispensed',
              _ => 'Pending',
            },
            label: '${tx.type} ${tx.quantity}',
          ),
        ],
      ),
      Text(
        [
          formatDay(t, tx.createdAt),
          if (tx.reason.isNotEmpty) tx.reason,
          if (tx.reference.isNotEmpty) tx.reference,
        ].join(' · '),
        style: AppTypography.small(),
      ),
    ],
  ),
);
