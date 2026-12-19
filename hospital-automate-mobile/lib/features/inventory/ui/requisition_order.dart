import 'package:material_ui/material_ui.dart';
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
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/inventory_repository.dart';

/// Web OrderDialog: order an approved requisition directly, or record
/// quotations to compare and accept one. The success message when an
/// order was placed.
Future<String?> showRequisitionOrder(
  BuildContext context, {
  required Requisition requisition,
  required List<Supplier> suppliers,
}) {
  final t = context.l10n;
  return showHmsModal<String>(
    context,
    title: t.reqOrderTitle(requisition.reference),
    body: _OrderBody(requisition: requisition, suppliers: suppliers),
    actions: (dialogContext) => [
      HmsButton(
        key: const ValueKey('req-order-close'),
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ],
  );
}

class _OrderBody extends StatefulWidget {
  const _OrderBody({required this.requisition, required this.suppliers});

  final Requisition requisition;
  final List<Supplier> suppliers;

  @override
  State<_OrderBody> createState() => _OrderBodyState();
}

class _OrderBodyState extends State<_OrderBody> {
  late final _services = AppScope.read(context);
  late final _costs = {
    for (final line in widget.requisition.lines)
      line.id: TextEditingController()..addListener(_refresh),
  };
  final _quoteRef = TextEditingController();
  List<Quotation> _quotes = const [];
  bool _quoteMode = false;
  int? _supplierId;
  DateTime? _validUntil;
  int _round = 0;
  bool _saving = false;
  String? _error;

  int get _hospitalId => _services.session.activeHospitalId ?? 0;

  void _refresh() => setState(() {});

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  @override
  void dispose() {
    for (final c in _costs.values) {
      c.dispose();
    }
    _quoteRef.dispose();
    super.dispose();
  }

  Future<void> _loadQuotes() async {
    try {
      final quotes = await _services.inventory.quotations(
        _hospitalId,
        widget.requisition.id,
      );
      if (mounted) setState(() => _quotes = quotes);
    } on Object {
      if (mounted) setState(() => _quotes = const []);
    }
  }

  /// Every line has a cost and a supplier is chosen (web `complete`).
  LineCosts? get _complete {
    if (_supplierId == null) return null;
    final costs = <int, double>{};
    for (final MapEntry(:key, :value) in _costs.entries) {
      final cost = double.tryParse(value.text.trim());
      if (cost == null || cost < 0) return null;
      costs[key] = cost;
    }
    return costs;
  }

  /// Runs [action]; on success closes with [message] when given.
  Future<void> _run(Future<void> Function() action, String? message) async {
    final t = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
      if (!mounted) return;
      if (message != null) Navigator.of(context).pop(message);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _placeOrder(LineCosts costs) => _run(
    () => _services.inventory.orderRequisition(
      widget.requisition.id,
      supplierId: _supplierId!,
      costs: costs,
      hospitalId: _hospitalId,
    ),
    context.l10n.reqOrdered,
  );

  /// A saved quotation stays here so several can be compared.
  Future<void> _saveQuote(LineCosts costs) async {
    final reference = _quoteRef.text.trim();
    await _run(
      () => _services.inventory.saveQuotation(
        QuotationDraft(
          requisitionId: widget.requisition.id,
          supplierId: _supplierId!,
          reference: reference.isEmpty
              ? 'Q-${DateTime.now().millisecondsSinceEpoch}'
              : reference,
          validUntil: _validUntil,
          costs: costs,
        ),
        _hospitalId,
      ),
      null,
    );
    if (!mounted || _error != null) return;
    for (final c in _costs.values) {
      c.clear();
    }
    _quoteRef.clear();
    setState(() {
      _supplierId = null;
      _validUntil = null;
      _round++;
    });
    await _loadQuotes();
  }

  Future<void> _pickValidUntil() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _validUntil ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) setState(() => _validUntil = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final costs = _complete;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final quote in _quotes) ...[_quoteRow(t, quote), gap()],
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            ChoiceChip(
              key: const ValueKey('req-mode-direct'),
              label: Text(t.reqDirect),
              selected: !_quoteMode,
              onSelected: (_) => setState(() => _quoteMode = false),
            ),
            ChoiceChip(
              key: const ValueKey('req-mode-quote'),
              label: Text(t.reqQuote),
              selected: _quoteMode,
              onSelected: (_) => setState(() => _quoteMode = true),
            ),
          ],
        ),
        gap(),
        KeyedSubtree(
          key: ValueKey('supplier-round-$_round'),
          child: DropdownButtonFormField<int>(
            key: const ValueKey('req-supplier'),
            initialValue: _supplierId,
            isExpanded: true,
            decoration: InputDecoration(labelText: '${t.supplier} *'),
            hint: Text(t.reqChoose),
            items: [
              for (final s in widget.suppliers)
                if (s.isActive)
                  DropdownMenuItem(value: s.id, child: Text(s.name)),
            ],
            onChanged: (v) => setState(() => _supplierId = v),
          ),
        ),
        if (_quoteMode) ...[
          gap(),
          HmsTextField(
            key: const ValueKey('req-quote-ref'),
            label: t.reqQuoteRef,
            controller: _quoteRef,
          ),
          gap(),
          HmsButton(
            label: '${t.reqValidUntil}: ${formatDay(t, _validUntil)}',
            icon: LucideIcons.calendarDays,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: _pickValidUntil,
          ),
        ],
        for (final line in widget.requisition.lines) ...[
          gap(),
          HmsTextField(
            key: ValueKey('req-cost-${line.id}'),
            label: t.reqLineCost(line.medicineName, '${line.quantity}'),
            controller: _costs[line.id]!,
            required: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
        if (_error != null) ...[
          gap(),
          HmsAlert(tone: AlertTone.danger, title: _error!),
        ],
        gap(),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: _quoteMode
              ? HmsButton(
                  key: const ValueKey('req-save-quote'),
                  label: t.reqSaveQuote,
                  surface: HmsSurface.card,
                  onPressed: costs == null || _saving
                      ? null
                      : () => _saveQuote(costs),
                )
              : HmsButton(
                  key: const ValueKey('req-place-order'),
                  label: t.reqPlaceOrder,
                  surface: HmsSurface.card,
                  onPressed: costs == null || _saving
                      ? null
                      : () => _placeOrder(costs),
                ),
        ),
      ],
    );
  }

  Widget _quoteRow(AppLocalizations t, Quotation quote) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quote.supplierName,
              style: AppTypography.body(weight: FontWeight.w600),
            ),
            Text(
              [
                formatRupees(quote.total),
                if (quote.validUntil != null)
                  t.reqValidUntilValue(formatDay(t, quote.validUntil)),
              ].join(' · '),
              style: AppTypography.small(),
            ),
            const SizedBox(height: AppSpacing.x1),
            StatusBadge(status: quote.status),
          ],
        ),
      ),
      if (quote.canAccept)
        HmsButton(
          key: ValueKey('quote-accept-${quote.id}'),
          label: t.reqAccept,
          surface: HmsSurface.card,
          onPressed: _saving
              ? null
              : () => _run(
                  () => _services.inventory.acceptQuotation(
                    quote.id,
                    _hospitalId,
                  ),
                  t.reqQuoteAccepted,
                ),
        ),
    ],
  );
}
