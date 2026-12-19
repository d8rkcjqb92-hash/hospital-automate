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
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';
import 'inventory_item_form.dart';

/// Web stock filter: All Stock, In Stock, Low Stock, Out of Stock.
enum _StockFilter { all, inStock, low, out }

int _reorderOf(Medicine m) => m.reorderLevel ?? defaultReorderLevel;

/// Web `stockStatus`.
_StockFilter _statusOf(Medicine m) => m.quantity == 0
    ? _StockFilter.out
    : m.quantity <= _reorderOf(m)
    ? _StockFilter.low
    : _StockFilter.inStock;

/// The web Inventory "Stock" tab: tiles, filters and the item list. The
/// store adjusts stock; the pharmacy and store edit and delete items.
class StockPanel extends StatefulWidget {
  const StockPanel({
    super.key,
    required this.loader,
    required this.suppliers,
    required this.canAdjust,
    required this.canEditItems,
  });

  final RecordLoader<List<Medicine>> loader;
  final List<Supplier> suppliers;
  final bool canAdjust;
  final bool canEditItems;

  @override
  State<StockPanel> createState() => _StockPanelState();
}

class _StockPanelState extends State<StockPanel> {
  _StockFilter _filter = _StockFilter.all;
  String? _category;
  String _search = '';
  ({String text, bool failed})? _notice;

  Future<void> _adjust(Medicine item) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final done = await _showAdjustForm(context, item);
    if (done != true || !mounted) return;
    setState(() => _notice = (text: t.invUpdated(item.name), failed: false));
    await widget.loader.load();
  }

  Future<void> _edit(Medicine item) async {
    setState(() => _notice = null);
    final saved = await showItemForm(
      context,
      item: item,
      suppliers: widget.suppliers,
    );
    if (saved == true && mounted) await widget.loader.load();
  }

  Future<void> _delete(Medicine item) async {
    final t = context.l10n;
    final services = AppScope.read(context);
    setState(() => _notice = null);
    final confirmed = await showHmsConfirm(
      context,
      title: item.name,
      message: t.itemDeleteConfirm,
      confirmLabel: t.apptDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await services.inventory.deleteItem(item.id);
      if (mounted) await widget.loader.load();
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _notice = (text: bookingErrorMessage(t, error), failed: true),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_notice case final notice?) ...[
        HmsAlert(
          tone: notice.failed ? AlertTone.danger : AlertTone.success,
          title: notice.text,
        ),
        const SizedBox(height: AppSpacing.x4),
      ],
      RecordSection<List<Medicine>>(
        loader: widget.loader,
        builder: (context, items) => _stock(context.l10n, items),
      ),
    ],
  );

  bool _matches(Medicine m, String query) =>
      (_filter == _StockFilter.all || _statusOf(m) == _filter) &&
      (_category == null || (m.category ?? 'General') == _category) &&
      (query.isEmpty ||
          [
            m.name,
            '${m.id}',
            m.category ?? '',
            m.supplierName ?? '',
          ].any((v) => v.toLowerCase().contains(query)));

  Widget _stock(AppLocalizations t, List<Medicine> items) {
    final low = items.where((m) => _statusOf(m) == _StockFilter.low).length;
    final out = items.where((m) => _statusOf(m) == _StockFilter.out).length;
    final units = items.fold<int>(0, (sum, m) => sum + m.quantity);
    final query = _search.trim().toLowerCase();
    final shown = [
      for (final m in items)
        if (_matches(m, query)) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tiles(t, items.length, units, low, out),
        const SizedBox(height: AppSpacing.x4),
        HmsSearchField(
          key: const ValueKey('inv-search'),
          hint: t.invSearch,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x3),
        _filters(t, items),
        const SizedBox(height: AppSpacing.x2),
        Text(
          t.invShown('${shown.length}', '${items.length}'),
          style: AppTypography.small(),
        ),
        const SizedBox(height: AppSpacing.x2),
        HmsCard(
          child: shown.isEmpty
              ? HmsEmptyState(
                  compact: true,
                  title: items.isEmpty ? t.invNoItems : t.invNone,
                )
              : HmsDividedColumn(children: [for (final m in shown) _row(t, m)]),
        ),
      ],
    );
  }

  Widget _tiles(AppLocalizations t, int items, int units, int low, int out) {
    Widget tile(String key, _StockFilter? filter, StatTile child) =>
        GestureDetector(
          key: ValueKey(key),
          onTap: filter == null ? null : () => setState(() => _filter = filter),
          child: child,
        );
    return StatTileGrid(
      children: [
        tile(
          'inv-tile-items',
          _StockFilter.all,
          StatTile(
            label: t.invItems,
            value: '$items',
            icon: LucideIcons.package,
          ),
        ),
        tile(
          'inv-tile-units',
          null,
          StatTile(
            label: t.invUnits,
            value: '$units',
            icon: LucideIcons.boxes,
            tone: HmsTone.success,
          ),
        ),
        tile(
          'inv-tile-low',
          _StockFilter.low,
          StatTile(
            label: t.invLow,
            value: '$low',
            icon: LucideIcons.packageMinus,
            tone: HmsTone.warning,
          ),
        ),
        tile(
          'inv-tile-out',
          _StockFilter.out,
          StatTile(
            label: t.invOut,
            value: '$out',
            icon: LucideIcons.packageX,
            tone: HmsTone.danger,
          ),
        ),
      ],
    );
  }

  /// Web category and stock-level selects.
  Widget _filters(AppLocalizations t, List<Medicine> items) {
    final categories = {for (final m in items) m.category ?? 'General'};
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String?>(
            key: const ValueKey('inv-category'),
            initialValue: _category,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.category),
            items: [
              DropdownMenuItem(value: null, child: Text(t.invAllCategories)),
              for (final c in categories)
                DropdownMenuItem(value: c, child: Text(categoryLabel(t, c))),
            ],
            onChanged: (v) => setState(() => _category = v),
          ),
        ),
        const SizedBox(width: AppSpacing.x2),
        Expanded(
          child: DropdownButtonFormField<_StockFilter>(
            // Rebuilt when a tile changes the filter.
            key: ValueKey('inv-level-${_filter.name}'),
            initialValue: _filter,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.status),
            items: [
              for (final (f, label) in [
                (_StockFilter.all, t.invAllStock),
                (_StockFilter.inStock, t.invInStock),
                (_StockFilter.low, t.invLowStock),
                (_StockFilter.out, t.invOutOfStock),
              ])
                DropdownMenuItem(value: f, child: Text(label)),
            ],
            onChanged: (v) => setState(() => _filter = v ?? _filter),
          ),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, Medicine m) {
    final status = _statusOf(m);
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.name, style: AppTypography.body(weight: FontWeight.w600)),
          Text(
            [
              t.invItemLine('${m.quantity}', m.unit ?? '', '${_reorderOf(m)}'),
              categoryLabel(t, m.category ?? 'General'),
              ?m.supplierName,
            ].join(' · '),
            style: AppTypography.small(),
          ),
          Text(
            [
              if ((m.batch ?? '').isNotEmpty) '${t.batch} ${m.batch}',
              '${t.expiryDate} ${expiryMonthLabel(m.expiryDate)}',
            ].join(' · '),
            style: AppTypography.small(),
          ),
          const SizedBox(height: AppSpacing.x1),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.x1,
            children: [
              StatusBadge(
                status: switch (status) {
                  _StockFilter.out => 'Out of Stock',
                  _StockFilter.low => 'Low Stock',
                  _ => 'Active',
                },
                label: switch (status) {
                  _StockFilter.out => t.invOutOfStock,
                  _StockFilter.low => t.invLowStock,
                  _ => t.invInStock,
                },
              ),
              ..._actions(t, m),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _actions(AppLocalizations t, Medicine m) => [
    if (widget.canAdjust)
      IconButton(
        key: ValueKey('stock-adjust-${m.id}'),
        tooltip: t.invUpdateStock,
        icon: const Icon(LucideIcons.arrowUpDown, size: 18),
        onPressed: () => _adjust(m),
      ),
    IconButton(
      key: ValueKey('stock-view-${m.id}'),
      tooltip: t.itemView,
      icon: const Icon(LucideIcons.eye, size: 18),
      onPressed: () => showItemDetails(context, m),
    ),
    if (widget.canEditItems) ...[
      IconButton(
        key: ValueKey('stock-edit-${m.id}'),
        tooltip: t.ptEdit,
        icon: const Icon(LucideIcons.pencil, size: 18),
        onPressed: () => _edit(m),
      ),
      IconButton(
        key: ValueKey('stock-delete-${m.id}'),
        tooltip: t.apptDelete,
        icon: const Icon(LucideIcons.trash2, size: 18),
        onPressed: () => _delete(m),
      ),
    ],
  ];
}

Future<bool?> _showAdjustForm(BuildContext context, Medicine item) {
  final t = context.l10n;
  final form = GlobalKey<_AdjustFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: t.invUpdateStock,
    description: [
      item.name,
      '${item.quantity} ${item.unit ?? ''}'.trim(),
    ].join(' · '),
    body: _AdjustForm(key: form, item: item, saving: saving),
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
          key: const ValueKey('adjust-save'),
          label: t.invUpdateStock,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _AdjustForm extends StatefulWidget {
  const _AdjustForm({super.key, required this.item, required this.saving});

  final Medicine item;
  final ValueNotifier<bool> saving;

  @override
  State<_AdjustForm> createState() => _AdjustFormState();
}

class _AdjustFormState extends State<_AdjustForm> {
  final _qty = TextEditingController();
  final _reason = TextEditingController();
  bool _add = true;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final item = widget.item;
    final quantity = int.tryParse(_qty.text.trim()) ?? 0;
    final problem = quantity <= 0
        ? t.invQtyPositive
        : !_add && quantity > item.quantity
        ? t.invOnlyAvailable('${item.quantity}', item.unit ?? '')
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await AppScope.read(context).inventory.adjustStock(
        medicineId: item.id,
        add: _add,
        quantity: quantity,
        reason: _reason.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        DropdownButtonFormField<bool>(
          key: const ValueKey('adjust-type'),
          initialValue: _add,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: true, child: Text(t.invAddStock)),
            DropdownMenuItem(value: false, child: Text(t.invRemoveStock)),
          ],
          onChanged: (v) => setState(() => _add = v ?? _add),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('adjust-qty'),
          label: t.invQuantity,
          controller: _qty,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('adjust-reason'),
          label: t.invReason,
          controller: _reason,
          placeholder: t.invReasonHint,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
