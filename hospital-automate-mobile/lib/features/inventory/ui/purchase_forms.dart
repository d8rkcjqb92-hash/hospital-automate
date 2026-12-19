import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/ui/patient_ui.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';

/// Shared footer: Cancel plus a submit button disabled while saving.
List<Widget> _footer(
  BuildContext dialogContext, {
  required String submitKey,
  required String submitLabel,
  required ValueNotifier<bool> saving,
  required VoidCallback onSubmit,
}) => [
  HmsButton(
    label: dialogContext.l10n.cancel,
    variant: HmsButtonVariant.secondary,
    surface: HmsSurface.card,
    onPressed: () => Navigator.of(dialogContext).pop(),
  ),
  ValueListenableBuilder<bool>(
    valueListenable: saving,
    builder: (_, busy, _) => HmsButton(
      key: ValueKey(submitKey),
      label: submitLabel,
      surface: HmsSurface.card,
      onPressed: busy ? null : onSubmit,
    ),
  ),
];

/// Web "New purchase order". The new order's reference when raised.
Future<String?> showOrderForm(
  BuildContext context, {
  required List<Supplier> suppliers,
  required List<Medicine> medicines,
}) {
  final t = context.l10n;
  final form = GlobalKey<_OrderFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<String>(
    context,
    title: t.poNew,
    body: _OrderForm(
      key: form,
      suppliers: suppliers,
      medicines: medicines,
      saving: saving,
    ),
    actions: (dialogContext) => _footer(
      dialogContext,
      submitKey: 'po-save',
      submitLabel: t.poRaise,
      saving: saving,
      onSubmit: () => form.currentState?.submit(),
    ),
  ).whenComplete(saving.dispose);
}

class _Line {
  int? medicineId;
  final quantity = TextEditingController();
  final unitCost = TextEditingController();

  void dispose() {
    quantity.dispose();
    unitCost.dispose();
  }
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({
    super.key,
    required this.suppliers,
    required this.medicines,
    required this.saving,
  });

  final List<Supplier> suppliers;
  final List<Medicine> medicines;
  final ValueNotifier<bool> saving;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends State<_OrderForm> {
  late int? _supplierId = widget.suppliers.firstOrNull?.id;
  final _reference = TextEditingController();
  DateTime _date = today();
  bool _consignment = false;
  final List<_Line> _lines = [_Line()];
  String? _error;

  @override
  void dispose() {
    _reference.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final chosen = _lines.where((l) => l.medicineId != null).toList();
    if (_supplierId == null ||
        _reference.text.trim().isEmpty ||
        chosen.isEmpty) {
      setState(() => _error = t.poNeedBasics);
      return;
    }
    final drafts = [
      for (final l in chosen)
        (
          medicineId: l.medicineId!,
          quantity: int.tryParse(l.quantity.text.trim()) ?? 0,
          unitCost: double.tryParse(l.unitCost.text.trim()) ?? -1,
        ),
    ];
    if (drafts.any((d) => d.quantity <= 0 || d.unitCost < 0)) {
      setState(() => _error = t.poNeedLineValues);
      return;
    }
    setState(() => _error = null);
    final services = AppScope.read(context);
    widget.saving.value = true;
    try {
      await services.inventory.createPurchase(
        PurchaseOrderDraft(
          supplierId: _supplierId!,
          reference: _reference.text,
          purchaseDate: _date,
          isConsignment: _consignment,
          lines: drafts,
        ),
        services.session.activeHospitalId ?? 0,
      );
      if (mounted) Navigator.of(context).pop(_reference.text.trim());
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickDate() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        DropdownButtonFormField<int>(
          key: const ValueKey('po-supplier'),
          initialValue: _supplierId,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.supplier} *'),
          items: [
            for (final s in widget.suppliers)
              DropdownMenuItem(value: s.id, child: Text(s.name)),
          ],
          onChanged: (v) => setState(() => _supplierId = v),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('po-reference'),
          label: t.poReference,
          controller: _reference,
          required: true,
          placeholder: t.poReferenceHint,
        ),
        gap(),
        HmsButton(
          key: const ValueKey('po-date'),
          label: '${t.poDate} *: ${formatDay(t, _date)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: _pickDate,
        ),
        CheckboxListTile(
          key: const ValueKey('po-consignment'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _consignment,
          title: Text(t.poConsignmentHint),
          onChanged: (v) => setState(() => _consignment = v ?? false),
        ),
        for (final (index, line) in _lines.indexed)
          KeyedSubtree(
            key: ObjectKey(line),
            child: _lineFields(t, index, line),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HmsButton(
            key: const ValueKey('po-add-line'),
            label: t.poAddItem,
            icon: LucideIcons.plus,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: () => setState(() => _lines.add(_Line())),
          ),
        ),
      ],
    );
  }

  Widget _lineFields(AppLocalizations t, int index, _Line line) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: ValueKey('po-item-$index'),
                initialValue: line.medicineId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: t.poItem('${index + 1}'),
                ),
                hint: Text(t.poSelectItem),
                items: [
                  for (final m in widget.medicines)
                    DropdownMenuItem(
                      value: m.id,
                      child: Text(m.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => line.medicineId = v),
              ),
            ),
            IconButton(
              key: ValueKey('po-remove-$index'),
              tooltip: t.poRemoveItem('${index + 1}'),
              icon: const Icon(LucideIcons.trash2, size: 18),
              onPressed: _lines.length == 1
                  ? null
                  : () => setState(() => _lines.removeAt(index).dispose()),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HmsTextField(
                key: ValueKey('po-qty-$index'),
                label: t.quantity,
                controller: line.quantity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: HmsTextField(
                key: ValueKey('po-cost-$index'),
                label: t.poUnitCost,
                controller: line.unitCost,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Web "Receive goods" (GRN). True when the receipt was recorded.
Future<bool?> showReceiptForm(BuildContext context, PurchaseOrder order) {
  final t = context.l10n;
  final form = GlobalKey<_ReceiptFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: t.poReceiveTitle(order.reference),
    description: order.supplierName,
    body: _ReceiptForm(key: form, order: order, saving: saving),
    actions: (dialogContext) => _footer(
      dialogContext,
      submitKey: 'grn-save',
      submitLabel: t.poRecord,
      saving: saving,
      onSubmit: () => form.currentState?.submit(),
    ),
  ).whenComplete(saving.dispose);
}

class _ReceiptLine {
  _ReceiptLine(this.line)
    : quantity = TextEditingController(text: '${line.remaining}'),
      batch = TextEditingController(text: line.batch),
      expiry = line.expiryDate;

  final PurchaseLine line;
  final TextEditingController quantity;
  final TextEditingController batch;
  DateTime? expiry;

  void dispose() {
    quantity.dispose();
    batch.dispose();
  }
}

class _ReceiptForm extends StatefulWidget {
  const _ReceiptForm({super.key, required this.order, required this.saving});

  final PurchaseOrder order;
  final ValueNotifier<bool> saving;

  @override
  State<_ReceiptForm> createState() => _ReceiptFormState();
}

class _ReceiptFormState extends State<_ReceiptForm> {
  final _reference = TextEditingController();
  final _receivedBy = TextEditingController();
  late final _lines = [for (final l in widget.order.lines) _ReceiptLine(l)];
  String? _error;

  @override
  void dispose() {
    _reference.dispose();
    _receivedBy.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  int _qty(_ReceiptLine l) => int.tryParse(l.quantity.text.trim()) ?? 0;

  Future<void> submit() async {
    final t = context.l10n;
    final taking = _lines.where((l) => _qty(l) > 0).toList();
    final over = taking.where((l) => _qty(l) > l.line.remaining).firstOrNull;
    final problem = _reference.text.trim().isEmpty
        ? t.poNeedInvoice
        : taking.isEmpty
        ? t.poNeedQty
        : over != null
        ? t.poOverReceive(over.line.medicineName, '${over.line.remaining}')
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    final services = AppScope.read(context);
    widget.saving.value = true;
    try {
      await services.inventory.receivePurchase(
        widget.order.id,
        GoodsReceiptDraft(
          reference: _reference.text,
          receiptDate: today(),
          receivedBy: _receivedBy.text,
          lines: [
            for (final l in taking)
              (
                purchaseItemId: l.line.id,
                quantity: _qty(l),
                batch: l.batch.text,
                expiryDate: l.expiry,
              ),
          ],
        ),
        services.session.activeHospitalId ?? 0,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickExpiry(_ReceiptLine line) async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: line.expiry ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) setState(() => line.expiry = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        HmsTextField(
          key: const ValueKey('grn-reference'),
          label: t.poInvoiceNo,
          controller: _reference,
          required: true,
          hint: t.poInvoiceHint,
        ),
        gap(),
        HmsTextField(label: t.poReceivedBy, controller: _receivedBy),
        for (final (index, line) in _lines.indexed) ...[
          gap(),
          Text(
            line.line.medicineName,
            style: AppTypography.body(weight: FontWeight.w600),
          ),
          Text(
            t.poStillToReceive('${line.line.remaining}'),
            style: AppTypography.small(),
          ),
          const SizedBox(height: AppSpacing.x2),
          HmsTextField(
            key: ValueKey('grn-qty-$index'),
            label: t.poQtyNow,
            controller: line.quantity,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: AppSpacing.x2),
          HmsTextField(label: t.batch, controller: line.batch),
          const SizedBox(height: AppSpacing.x2),
          HmsButton(
            label: '${t.expiryDate}: ${formatDay(t, line.expiry)}',
            icon: LucideIcons.calendarDays,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: () => _pickExpiry(line),
          ),
        ],
      ],
    );
  }
}

/// The web prompt before cancelling an order. Null when kept.
Future<String?> askCancelReason(BuildContext context, PurchaseOrder order) =>
    askReason(
      context,
      title: context.l10n.poCancelTitle(order.reference),
      confirmLabel: context.l10n.poCancelOrder,
      keyPrefix: 'po-cancel',
    );

/// The web usePrompt: a required reason, then a danger button. Null when
/// kept. Keys: `<keyPrefix>-reason` and `<keyPrefix>-confirm`.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  required String keyPrefix,
}) {
  final t = context.l10n;
  final ready = ValueNotifier<String?>(null);
  return showHmsModal<String>(
    context,
    title: title,
    body: _CancelReason(ready: ready, fieldKey: '$keyPrefix-reason'),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<String?>(
        valueListenable: ready,
        builder: (_, reason, _) => HmsButton(
          key: ValueKey('$keyPrefix-confirm'),
          label: confirmLabel,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: reason == null
              ? null
              : () => Navigator.of(dialogContext).pop(reason),
        ),
      ),
    ],
  ).whenComplete(ready.dispose);
}

/// Owns its controller, so it lives exactly as long as the sheet.
class _CancelReason extends StatefulWidget {
  const _CancelReason({required this.ready, required this.fieldKey});

  final ValueNotifier<String?> ready;
  final String fieldKey;

  @override
  State<_CancelReason> createState() => _CancelReasonState();
}

class _CancelReasonState extends State<_CancelReason> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final reason = _controller.text.trim();
      widget.ready.value = reason.isEmpty ? null : reason;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmsTextField(
    key: ValueKey(widget.fieldKey),
    label: context.l10n.invReason,
    controller: _controller,
    required: true,
  );
}
