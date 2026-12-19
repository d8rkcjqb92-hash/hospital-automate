import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';
import 'purchase_forms.dart';

/// The web Inventory "Purchase orders" tab (PurchaseOrdersPanel.jsx): raise
/// an order, receive goods against it (GRN), cancel it before any arrive.
class PurchasesPanel extends StatefulWidget {
  const PurchasesPanel({
    super.key,
    required this.loader,
    required this.suppliers,
    required this.medicines,
    required this.canEdit,
    required this.canCancel,
    required this.onStockChanged,
  });

  final RecordLoader<List<PurchaseOrder>> loader;
  final List<Supplier> suppliers;
  final List<Medicine> medicines;
  final bool canEdit;
  final bool canCancel;

  /// Receiving adds stock, so the stock tab reloads.
  final VoidCallback onStockChanged;

  @override
  State<PurchasesPanel> createState() => _PurchasesPanelState();
}

class _PurchasesPanelState extends State<PurchasesPanel> {
  ({String text, bool failed})? _notice;

  List<Supplier> get _active => [
    for (final s in widget.suppliers)
      if (s.isActive) s,
  ];

  void _say(String text, {bool failed = false}) =>
      setState(() => _notice = (text: text, failed: failed));

  Future<void> _newOrder() async {
    setState(() => _notice = null);
    final reference = await showOrderForm(
      context,
      suppliers: _active,
      medicines: widget.medicines,
    );
    if (reference == null || !mounted) return;
    _say(context.l10n.poRaised(reference));
    await widget.loader.load();
  }

  Future<void> _receive(PurchaseOrder order) async {
    setState(() => _notice = null);
    final done = await showReceiptForm(context, order);
    if (done != true || !mounted) return;
    _say(context.l10n.poReceived(order.reference));
    widget.onStockChanged();
    await widget.loader.load();
  }

  Future<void> _cancel(PurchaseOrder order) async {
    final t = context.l10n;
    final services = AppScope.read(context);
    setState(() => _notice = null);
    final reason = await askCancelReason(context, order);
    if (reason == null || !mounted) return;
    try {
      await services.inventory.cancelPurchase(
        order.id,
        reason,
        services.session.activeHospitalId ?? 0,
      );
      if (!mounted) return;
      _say(t.poCancelled(order.reference));
      await widget.loader.load();
    } on Object catch (error) {
      if (mounted) _say(bookingErrorMessage(t, error), failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final canRaise = widget.canEdit && _active.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canRaise) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HmsButton(
              key: const ValueKey('po-new'),
              label: t.poNew,
              icon: LucideIcons.plus,
              onPressed: _newOrder,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        if (_notice case final notice?) ...[
          HmsAlert(
            tone: notice.failed ? AlertTone.danger : AlertTone.success,
            title: notice.text,
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        RecordSection<List<PurchaseOrder>>(
          loader: widget.loader,
          builder: (context, orders) => HmsCard(
            child: orders.isEmpty
                ? HmsEmptyState(
                    compact: true,
                    title: t.poNone,
                    description: _active.isEmpty
                        ? t.poAddSupplierFirst
                        : t.poNoneHint,
                  )
                : HmsDividedColumn(
                    children: [for (final o in orders) _row(t, o)],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, PurchaseOrder o) {
    final items = o.lines
        .map(
          (l) => '${l.medicineName} ${l.quantityReceived}/${l.quantityOrdered}',
        )
        .join(', ');
    return Padding(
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
                o.reference,
                style: AppTypography.body(weight: FontWeight.w600),
              ),
              StatusBadge(status: o.status),
              if (o.isConsignment)
                StatusBadge(status: 'Consignment', label: t.poConsignment),
            ],
          ),
          Text(
            [
              o.supplierName,
              formatDay(t, o.purchaseDate),
              t.poTotal(formatRupees(o.total)),
            ].where((v) => v.isNotEmpty).join(' · '),
            style: AppTypography.small(),
          ),
          if (items.isNotEmpty) Text(items, style: AppTypography.small()),
          if (o.cancelReason.isNotEmpty)
            Text(o.cancelReason, style: AppTypography.small()),
          if (widget.canEdit &&
              (o.canReceive || (widget.canCancel && o.canCancel)))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.x2),
              child: Wrap(
                spacing: AppSpacing.x2,
                runSpacing: AppSpacing.x2,
                children: [
                  if (o.canReceive)
                    HmsButton(
                      key: ValueKey('po-receive-${o.id}'),
                      label: t.poReceive,
                      icon: LucideIcons.packageCheck,
                      variant: HmsButtonVariant.secondary,
                      onPressed: () => _receive(o),
                    ),
                  if (widget.canCancel && o.canCancel)
                    HmsButton(
                      key: ValueKey('po-cancel-${o.id}'),
                      label: t.poCancelOrder,
                      variant: HmsButtonVariant.ghost,
                      onPressed: () => _cancel(o),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
