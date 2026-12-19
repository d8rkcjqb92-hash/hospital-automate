import 'dart:math';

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

/// The web shows the latest issues only.
const _shownIssues = 15;

typedef _Movements = ({
  List<Department> departments,
  List<StockIssue> issues,
  List<ReceivedLine> lines,
});

String _newIssueKey() =>
    'iss-${DateTime.now().millisecondsSinceEpoch}-'
    '${Random().nextInt(1 << 32).toRadixString(36)}';

/// The web Inventory "Issues & returns" tab (StockMovementsPanel.jsx):
/// stock out of the store other than by sale. The server refuses anything
/// that would go below zero or return more than was received.
class MovementsPanel extends StatefulWidget {
  const MovementsPanel({
    super.key,
    required this.medicines,
    required this.canEdit,
    required this.onStockChanged,
  });

  final List<Medicine> medicines;
  final bool canEdit;
  final VoidCallback onStockChanged;

  @override
  State<MovementsPanel> createState() => _MovementsPanelState();
}

class _MovementsPanelState extends State<MovementsPanel> {
  late final _services = AppScope.read(context);
  late final RecordLoader<_Movements> _loader = RecordLoader(_load);
  final _quantity = TextEditingController();
  final _receivedBy = TextEditingController();
  int? _departmentId;
  int? _medicineId;
  String _issueKey = _newIssueKey();
  int _round = 0;
  bool _saving = false;
  ({String text, bool failed})? _notice;

  int get _hospitalId => _services.session.activeHospitalId ?? 0;

  Future<_Movements> _load() async {
    final results = await Future.wait([
      _services.hospital.departments(hospitalId: _hospitalId),
      _services.inventory.stockIssues(_hospitalId),
      _services.inventory.receivedLines(_hospitalId),
    ]);
    return (
      departments: results[0] as List<Department>,
      issues: results[1] as List<StockIssue>,
      lines: results[2] as List<ReceivedLine>,
    );
  }

  @override
  void initState() {
    super.initState();
    _loader.load();
  }

  @override
  void dispose() {
    _loader.dispose();
    _quantity.dispose();
    _receivedBy.dispose();
    super.dispose();
  }

  Future<void> _done(String message) async {
    setState(() => _notice = (text: message, failed: false));
    widget.onStockChanged();
    await _loader.load();
  }

  void _fail(String message) =>
      setState(() => _notice = (text: message, failed: true));

  Future<void> _issue() async {
    final t = context.l10n;
    final quantity = int.tryParse(_quantity.text.trim()) ?? 0;
    if (_departmentId == null || _medicineId == null || quantity <= 0) {
      _fail(t.mvNeedIssue);
      return;
    }
    setState(() {
      _saving = true;
      _notice = null;
    });
    try {
      await _services.inventory.issueStock(
        StockIssueDraft(
          departmentId: _departmentId!,
          medicineId: _medicineId!,
          quantity: quantity,
          receivedBy: _receivedBy.text,
          idempotencyKey: _issueKey,
        ),
        _hospitalId,
      );
      if (!mounted) return;
      _quantity.clear();
      _receivedBy.clear();
      setState(() {
        _departmentId = _medicineId = null;
        _issueKey = _newIssueKey();
        _round++;
      });
      await _done(t.mvIssued);
    } on Object catch (error) {
      if (mounted) _fail(bookingErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _lineAction(ReceivedLine line, {required bool settle}) async {
    setState(() => _notice = null);
    final message = await _showLineForm(context, line, settle: settle);
    if (message != null && mounted) await _done(message);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_notice case final notice?) ...[
          HmsAlert(
            tone: notice.failed ? AlertTone.danger : AlertTone.success,
            title: notice.text,
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        RecordSection<_Movements>(
          loader: _loader,
          builder: (context, data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.mvIssueTitle, style: AppTypography.cardTitle()),
              const SizedBox(height: AppSpacing.x3),
              if (widget.canEdit) ...[
                _issueForm(t, data.departments),
                const SizedBox(height: AppSpacing.x3),
              ],
              _issueList(t, data.issues),
              const SizedBox(height: AppSpacing.x5),
              Text(t.mvReceivedTitle, style: AppTypography.cardTitle()),
              const SizedBox(height: AppSpacing.x3),
              _receivedList(t, data.lines),
            ],
          ),
        ),
      ],
    );
  }

  Widget _issueForm(AppLocalizations t, List<Department> departments) {
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return HmsCard(
      child: Padding(
        padding: AppSpacing.cardRow,
        child: KeyedSubtree(
          key: ValueKey('issue-round-$_round'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                key: const ValueKey('issue-department'),
                initialValue: _departmentId,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.department),
                hint: Text(t.reqChoose),
                items: [
                  for (final d in departments)
                    DropdownMenuItem(value: d.id, child: Text(d.name)),
                ],
                onChanged: (v) => setState(() => _departmentId = v),
              ),
              gap(),
              DropdownButtonFormField<int>(
                key: const ValueKey('issue-item'),
                initialValue: _medicineId,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.mvItem),
                hint: Text(t.reqChoose),
                items: [
                  for (final m in widget.medicines)
                    if (m.quantity > 0)
                      DropdownMenuItem(
                        value: m.id,
                        child: Text(
                          '${m.name} · ${m.quantity}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                ],
                onChanged: (v) => setState(() => _medicineId = v),
              ),
              gap(),
              HmsTextField(
                key: const ValueKey('issue-qty'),
                label: t.quantity,
                controller: _quantity,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              gap(),
              HmsTextField(
                key: const ValueKey('issue-received-by'),
                label: t.poReceivedBy,
                controller: _receivedBy,
              ),
              gap(),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HmsButton(
                  key: const ValueKey('issue-save'),
                  label: t.mvIssue,
                  icon: LucideIcons.arrowRightLeft,
                  surface: HmsSurface.card,
                  onPressed: _saving ? null : _issue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _issueList(AppLocalizations t, List<StockIssue> issues) => HmsCard(
    child: issues.isEmpty
        ? HmsEmptyState(compact: true, title: t.mvNoIssues)
        : HmsDividedColumn(
            children: [
              for (final row in issues.take(_shownIssues))
                Padding(
                  padding: AppSpacing.cardRow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.mvIssueLine(
                          '${row.quantity}',
                          [
                            row.medicineName,
                            if (row.batch.isNotEmpty) row.batch,
                          ].join(' · '),
                          row.departmentName,
                        ),
                        style: AppTypography.body(weight: FontWeight.w600),
                      ),
                      Text(
                        [
                          formatDateTime(t, row.createdAt),
                          if (row.issuedByName.isNotEmpty)
                            t.mvIssuedBy(
                              row.receivedByName.isEmpty
                                  ? row.issuedByName
                                  : '${row.issuedByName} → ${row.receivedByName}',
                            ),
                        ].join(' · '),
                        style: AppTypography.small(),
                      ),
                    ],
                  ),
                ),
            ],
          ),
  );

  Widget _receivedList(AppLocalizations t, List<ReceivedLine> lines) => HmsCard(
    child: lines.isEmpty
        ? HmsEmptyState(compact: true, title: t.mvNoReceived)
        : HmsDividedColumn(
            children: [for (final line in lines) _receivedRow(t, line)],
          ),
  );

  Widget _receivedRow(AppLocalizations t, ReceivedLine line) => Padding(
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
              [
                line.medicineName,
                if (line.batch.isNotEmpty) line.batch,
              ].join(' · '),
              style: AppTypography.body(weight: FontWeight.w600),
            ),
            if (line.isConsignment)
              StatusBadge(status: 'Consignment', label: t.poConsignment),
          ],
        ),
        Text(
          [
            line.receiptReference,
            line.supplierName,
            t.mvOpen('${line.openQuantity}', '${line.quantityReceived}'),
          ].where((v) => v.isNotEmpty).join(' · '),
          style: AppTypography.small(),
        ),
        if (widget.canEdit)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.x2),
            child: Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: [
                HmsButton(
                  key: ValueKey('line-return-${line.id}'),
                  label: t.mvReturn,
                  variant: HmsButtonVariant.ghost,
                  onPressed: () => _lineAction(line, settle: false),
                ),
                if (line.isConsignment)
                  HmsButton(
                    key: ValueKey('line-settle-${line.id}'),
                    label: t.mvRecordUse,
                    variant: HmsButtonVariant.secondary,
                    onPressed: () => _lineAction(line, settle: true),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Web "Return to supplier" / "Record consignment use". The success
/// message when saved.
Future<String?> _showLineForm(
  BuildContext context,
  ReceivedLine line, {
  required bool settle,
}) {
  final t = context.l10n;
  final form = GlobalKey<_LineFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<String>(
    context,
    title: settle ? t.mvSettleTitle : t.mvReturn,
    description: [
      line.medicineName,
      line.receiptReference,
      t.mvUpTo('${line.openQuantity}'),
      t.mvEach(formatRupees(line.unitCost)),
    ].join(' · '),
    body: _LineForm(key: form, line: line, settle: settle, saving: saving),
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
          key: const ValueKey('line-save'),
          label: t.adminSave,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _LineForm extends StatefulWidget {
  const _LineForm({
    super.key,
    required this.line,
    required this.settle,
    required this.saving,
  });

  final ReceivedLine line;
  final bool settle;
  final ValueNotifier<bool> saving;

  @override
  State<_LineForm> createState() => _LineFormState();
}

class _LineFormState extends State<_LineForm> {
  final _quantity = TextEditingController();
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final line = widget.line;
    final quantity = int.tryParse(_quantity.text.trim()) ?? 0;
    final problem = quantity <= 0 || quantity > line.openQuantity
        ? t.mvNeedQty('${line.openQuantity}')
        : !widget.settle && _text.text.trim().isEmpty
        ? t.mvNeedReason
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId ?? 0;
    widget.saving.value = true;
    try {
      if (widget.settle) {
        await services.inventory.settleConsignment(
          lineId: line.id,
          quantity: quantity,
          reference: _text.text,
          hospitalId: hospitalId,
        );
      } else {
        await services.inventory.returnToSupplier(
          lineId: line.id,
          quantity: quantity,
          reason: _text.text,
          hospitalId: hospitalId,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(widget.settle ? t.mvSettled : t.mvReturned);
      }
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
        HmsTextField(
          key: const ValueKey('line-qty'),
          label: t.quantity,
          controller: _quantity,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: AppSpacing.x3),
        widget.settle
            ? HmsTextField(
                key: const ValueKey('line-text'),
                label: t.mvBillRef,
                controller: _text,
              )
            : HmsTextField(
                key: const ValueKey('line-text'),
                label: t.invReason,
                controller: _text,
                required: true,
                placeholder: t.mvReasonHint,
              ),
      ],
    );
  }
}
