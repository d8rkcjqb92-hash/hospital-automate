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
import '../../hospital/data/hospital_models.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../pharmacy/data/pharmacy_models.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';
import 'purchase_forms.dart' show askReason;
import 'requisition_order.dart';

/// The web Inventory "Requisitions" tab (RequisitionsPanel.jsx): requests
/// for stock, approved or rejected by an administrator or manager, then
/// ordered from a supplier directly or through a quotation.
class RequisitionsPanel extends StatefulWidget {
  const RequisitionsPanel({
    super.key,
    required this.loader,
    required this.medicines,
    required this.suppliers,
    required this.canRaise,
    required this.canApprove,
    required this.canOrder,
    required this.onOrdered,
  });

  final RecordLoader<List<Requisition>> loader;
  final List<Medicine> medicines;
  final List<Supplier> suppliers;
  final bool canRaise;
  final bool canApprove;
  final bool canOrder;

  /// An order was placed, so the purchase orders tab reloads.
  final VoidCallback onOrdered;

  @override
  State<RequisitionsPanel> createState() => _RequisitionsPanelState();
}

class _RequisitionsPanelState extends State<RequisitionsPanel> {
  ({String text, bool failed})? _notice;

  Future<void> _saved(String? message, {bool ordered = false}) async {
    if (message == null || !mounted) return;
    setState(() => _notice = (text: message, failed: false));
    if (ordered) widget.onOrdered();
    await widget.loader.load();
  }

  Future<void> _raise() async {
    setState(() => _notice = null);
    await _saved(await _showNewRequisition(context, widget.medicines));
  }

  Future<void> _decide(Requisition row, {required bool approve}) async {
    final t = context.l10n;
    final services = AppScope.read(context);
    setState(() => _notice = null);
    var note = '';
    if (!approve) {
      final reason = await askReason(
        context,
        title: t.reqRejectTitle(row.reference),
        confirmLabel: t.reqReject,
        keyPrefix: 'req-reject',
      );
      if (reason == null || !mounted) return;
      note = reason;
    }
    try {
      await services.inventory.decideRequisition(
        row.id,
        approve: approve,
        note: note,
        hospitalId: services.session.activeHospitalId ?? 0,
      );
      await _saved(approve ? t.reqApproved : t.reqRejected);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _notice = (text: bookingErrorMessage(t, error), failed: true),
        );
      }
    }
  }

  Future<void> _order(Requisition row) async {
    setState(() => _notice = null);
    final message = await showRequisitionOrder(
      context,
      requisition: row,
      suppliers: widget.suppliers,
    );
    await _saved(message, ordered: true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.reqIntro, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x3),
        if (widget.canRaise) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HmsButton(
              key: const ValueKey('req-new'),
              label: t.reqNew,
              icon: LucideIcons.plus,
              onPressed: _raise,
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
        RecordSection<List<Requisition>>(
          loader: widget.loader,
          builder: (context, rows) => HmsCard(
            child: rows.isEmpty
                ? HmsEmptyState(compact: true, title: t.reqNone)
                : HmsDividedColumn(
                    children: [for (final row in rows) _row(t, row)],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, Requisition row) {
    final decide = row.awaitsDecision && widget.canApprove;
    final order = row.canOrder && widget.canOrder;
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
                row.reference,
                style: AppTypography.body(weight: FontWeight.w600),
              ),
              StatusBadge(status: row.status),
            ],
          ),
          Text(
            [
              if (row.departmentName.isEmpty)
                t.reqStore
              else
                row.departmentName,
              if (row.requestedByName.isNotEmpty)
                t.reqRequestedBy(row.requestedByName),
            ].join(' · '),
            style: AppTypography.small(),
          ),
          Text(
            row.lines
                .map((l) => '${l.medicineName} × ${l.quantity}')
                .join(', '),
            style: AppTypography.small(),
          ),
          for (final extra in [row.decisionNote, row.purchaseReference])
            if (extra.isNotEmpty) Text(extra, style: AppTypography.small()),
          if (decide || order)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.x2),
              child: Wrap(
                spacing: AppSpacing.x2,
                runSpacing: AppSpacing.x2,
                children: [
                  if (decide) ...[
                    HmsButton(
                      key: ValueKey('req-approve-${row.id}'),
                      label: t.reqApprove,
                      onPressed: () => _decide(row, approve: true),
                    ),
                    HmsButton(
                      key: ValueKey('req-reject-${row.id}'),
                      label: t.reqReject,
                      variant: HmsButtonVariant.ghost,
                      onPressed: () => _decide(row, approve: false),
                    ),
                  ],
                  if (order)
                    HmsButton(
                      key: ValueKey('req-order-${row.id}'),
                      label: t.reqOrder,
                      variant: HmsButtonVariant.secondary,
                      onPressed: () => _order(row),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Web NewRequisition. The success message when raised.
Future<String?> _showNewRequisition(
  BuildContext context,
  List<Medicine> medicines,
) {
  final t = context.l10n;
  final form = GlobalKey<_NewRequisitionState>();
  final saving = ValueNotifier(false);
  return showHmsModal<String>(
    context,
    title: t.reqNew,
    body: _NewRequisition(key: form, medicines: medicines, saving: saving),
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
          key: const ValueKey('req-save'),
          label: t.reqRaise,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _Line {
  int? medicineId;
  final quantity = TextEditingController();
}

class _NewRequisition extends StatefulWidget {
  const _NewRequisition({
    super.key,
    required this.medicines,
    required this.saving,
  });

  final List<Medicine> medicines;
  final ValueNotifier<bool> saving;

  @override
  State<_NewRequisition> createState() => _NewRequisitionState();
}

class _NewRequisitionState extends State<_NewRequisition> {
  late final _services = AppScope.read(context);
  final _reason = TextEditingController();
  final List<_Line> _lines = [_Line()];
  List<Department> _departments = const [];
  int? _departmentId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  @override
  void dispose() {
    _reason.dispose();
    for (final line in _lines) {
      line.quantity.dispose();
    }
    super.dispose();
  }

  /// Like the web, a failed load leaves only "Store (no department)".
  Future<void> _loadDepartments() async {
    try {
      final list = await _services.hospital.departments(
        hospitalId: _services.session.activeHospitalId,
      );
      if (mounted) setState(() => _departments = list);
    } on Object {
      if (mounted) setState(() => _departments = const []);
    }
  }

  Future<void> submit() async {
    final t = context.l10n;
    final lines = [
      for (final l in _lines)
        if (l.medicineId != null &&
            (int.tryParse(l.quantity.text.trim()) ?? 0) > 0)
          (medicineId: l.medicineId!, quantity: int.parse(l.quantity.text)),
    ];
    if (lines.isEmpty) {
      setState(() => _error = t.reqNeedLine);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await _services.inventory.raiseRequisition(
        RequisitionDraft(
          departmentId: _departmentId,
          reason: _reason.text,
          lines: lines,
        ),
        _services.session.activeHospitalId ?? 0,
      );
      if (mounted) Navigator.of(context).pop(t.reqRaised);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int?>(
          key: const ValueKey('req-department'),
          initialValue: _departmentId,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.department),
          items: [
            DropdownMenuItem(value: null, child: Text(t.reqStoreNone)),
            for (final d in _departments)
              DropdownMenuItem(value: d.id, child: Text(d.name)),
          ],
          onChanged: (v) => setState(() => _departmentId = v),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('req-reason'),
          label: t.invReason,
          controller: _reason,
          placeholder: t.reqReasonHint,
        ),
        for (final (index, line) in _lines.indexed) ...[
          gap(),
          KeyedSubtree(key: ObjectKey(line), child: _lineRow(t, index, line)),
        ],
        gap(),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: HmsButton(
            key: const ValueKey('req-add-line'),
            label: t.poAddItem,
            icon: LucideIcons.plus,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: () => setState(() => _lines.add(_Line())),
          ),
        ),
        if (_error != null) ...[
          gap(),
          HmsAlert(tone: AlertTone.danger, title: _error!),
        ],
      ],
    );
  }

  Widget _lineRow(AppLocalizations t, int index, _Line line) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 3,
        child: DropdownButtonFormField<int>(
          key: ValueKey('req-item-$index'),
          initialValue: line.medicineId,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.poItem('${index + 1}')),
          hint: Text(t.reqChoose),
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
      const SizedBox(width: AppSpacing.x2),
      Expanded(
        flex: 2,
        child: HmsTextField(
          key: ValueKey('req-qty-$index'),
          label: t.quantity,
          controller: line.quantity,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ),
      IconButton(
        tooltip: t.reqRemoveLine,
        icon: const Icon(LucideIcons.trash2, size: 18),
        onPressed: _lines.length == 1
            ? null
            : () => setState(() => _lines.removeAt(index).quantity.dispose()),
      ),
    ],
  );
}
