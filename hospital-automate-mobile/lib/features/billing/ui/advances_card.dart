import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/record_picker.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/data/doctor_models.dart' show PatientSummary;
import '../../laboratory/ui/lab_new_order_screen.dart' show patientSubtitle;
import '../../patient/data/record_models.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/billing_extras.dart';
import '../data/billing_models.dart';
import 'billing_ui.dart' show paymentMethodLabel;

enum _Action { deposit, adjust, refund }

/// Web AdvancePayments card (H4): money a patient deposits before or during
/// care, adjusted against bills or refunded. The server keeps the balance
/// and the ledger; each movement carries its own idempotency key.
class AdvancesCard extends StatefulWidget {
  const AdvancesCard({super.key, required this.onChanged});

  /// A movement was saved, so bills may have changed.
  final VoidCallback onChanged;

  @override
  State<AdvancesCard> createState() => _AdvancesCardState();
}

class _AdvancesCardState extends State<AdvancesCard> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<AdvanceAccount>> _loader = RecordLoader(
    () => _services.billingExtras.advances(
      _services.session.activeHospitalId ?? 0,
    ),
  );
  late final bool _canRefund = advanceRefundRoles.contains(
    _services.session.state.activeRole,
  );
  int? _open;
  String? _notice;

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

  Future<void> _start(_Action action, [AdvanceAccount? account]) async {
    setState(() => _notice = null);
    final message = await _showAdvanceForm(context, action, account);
    if (message == null || !mounted) return;
    setState(() => _notice = message);
    widget.onChanged();
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.advTitle, icon: LucideIcons.wallet),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.advIntro, style: AppTypography.small()),
                const SizedBox(height: AppSpacing.x3),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HmsButton(
                    key: const ValueKey('adv-receive'),
                    label: t.advReceive,
                    icon: LucideIcons.wallet,
                    size: HmsButtonSize.small,
                    surface: HmsSurface.card,
                    onPressed: () => _start(_Action.deposit),
                  ),
                ),
                if (_notice != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(tone: AlertTone.success, title: _notice!),
                ],
              ],
            ),
          ),
          RecordSection<List<AdvanceAccount>>(
            loader: _loader,
            skeletons: 1,
            builder: (context, accounts) => accounts.isEmpty
                ? HmsEmptyState(compact: true, title: t.advNone)
                : HmsDividedColumn(
                    children: [for (final a in accounts) _account(t, a)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _account(AppLocalizations t, AdvanceAccount a) {
    final expanded = _open == a.id;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: ValueKey('adv-toggle-${a.id}'),
            onTap: () => setState(() => _open = expanded ? null : a.id),
            child: Row(
              children: [
                Icon(
                  expanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                  size: 16,
                ),
                const SizedBox(width: AppSpacing.x1),
                Expanded(
                  child: Text(
                    a.patientName,
                    style: AppTypography.body(weight: FontWeight.w600),
                  ),
                ),
                Text(
                  formatRupees(a.balance),
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          if (a.hasBalance)
            Wrap(
              spacing: AppSpacing.x2,
              children: [
                HmsButton(
                  key: ValueKey('adv-adjust-${a.id}'),
                  label: t.advAdjust,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: () => _start(_Action.adjust, a),
                ),
                if (_canRefund)
                  HmsButton(
                    key: ValueKey('adv-refund-${a.id}'),
                    label: t.advRefund,
                    size: HmsButtonSize.small,
                    variant: HmsButtonVariant.ghost,
                    surface: HmsSurface.card,
                    onPressed: () => _start(_Action.refund, a),
                  ),
              ],
            ),
          if (expanded)
            for (final move in a.moves) _move(t, move),
        ],
      ),
    );
  }

  Widget _move(AppLocalizations t, AdvanceMove move) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.x2),
    child: Wrap(
      spacing: AppSpacing.x2,
      runSpacing: AppSpacing.x1,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        StatusBadge(
          status: move.kind == 'deposit' || move.kind == 'returned'
              ? 'Paid'
              : 'Pending',
          label: switch (move.kind) {
            'deposit' => t.advKindDeposit,
            'applied' => t.advKindApplied,
            'returned' => t.advKindReturned,
            'refund' => t.advKindRefund,
            _ => move.kind,
          },
        ),
        Text(
          [
            formatRupees(move.amount),
            if (move.invoiceNumber.isNotEmpty) move.invoiceNumber,
            if (move.receiptNumber.isNotEmpty) move.receiptNumber,
            formatDateTime(t, move.createdAt),
            if (move.createdByName.isNotEmpty) move.createdByName,
            if (move.reference.isNotEmpty) '— ${move.reference}',
          ].join(' · '),
          style: AppTypography.small(),
        ),
      ],
    ),
  );
}

/// The web advance dialog. The success message when saved.
Future<String?> _showAdvanceForm(
  BuildContext context,
  _Action action,
  AdvanceAccount? account,
) {
  final t = context.l10n;
  final form = GlobalKey<_AdvanceFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<String>(
    context,
    title: switch (action) {
      _Action.deposit => t.advReceive,
      _Action.adjust => t.advAdjustTitle,
      _Action.refund => t.advRefundTitle,
    },
    body: _AdvanceForm(
      key: form,
      action: action,
      account: account,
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
          key: const ValueKey('adv-save'),
          label: t.adminSave,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _AdvanceForm extends StatefulWidget {
  const _AdvanceForm({
    super.key,
    required this.action,
    required this.account,
    required this.saving,
  });

  final _Action action;
  final AdvanceAccount? account;
  final ValueNotifier<bool> saving;

  @override
  State<_AdvanceForm> createState() => _AdvanceFormState();
}

class _AdvanceFormState extends State<_AdvanceForm> {
  late final _services = AppScope.read(context);
  final _amount = TextEditingController();
  final _text = TextEditingController();

  /// One key per dialog: a retried save of the same movement counts once.
  final String _key = ApiClient.newIdempotencyKey();
  PatientSummary? _patient;
  String _method = paymentMethods.first;
  List<Invoice> _bills = const [];
  int? _billId;
  String? _error;

  _Action get _action => widget.action;

  @override
  void initState() {
    super.initState();
    if (_action == _Action.adjust) _loadBills();
  }

  @override
  void dispose() {
    _amount.dispose();
    _text.dispose();
    super.dispose();
  }

  /// Bills of this patient that still have something to pay.
  Future<void> _loadBills() async {
    try {
      final all = await _services.billing.invoices();
      if (!mounted) return;
      setState(
        () => _bills = [
          for (final inv in all)
            if (inv.patientId == widget.account?.patientId &&
                inv.status != 'Cancelled' &&
                (inv.balanceDue ?? 0) > 0)
              inv,
        ],
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = bookingErrorMessage(context.l10n, error));
      }
    }
  }

  String? _problem(AppLocalizations t, String? amount) {
    if (amount == null) return t.advNeedAmount;
    return switch (_action) {
      _Action.deposit when _patient == null => t.advNeedPatient,
      _Action.adjust when _billId == null => t.advNeedBill,
      _Action.refund when _text.text.trim().isEmpty => t.advNeedReason,
      _ => null,
    };
  }

  /// Sends the one movement; its success message.
  Future<String> _send(AppLocalizations t, String amount) async {
    final extras = _services.billingExtras;
    if (_action == _Action.deposit) {
      await extras.depositAdvance((
        patientId: _patient!.id,
        amount: amount,
        method: _method,
        reference: _text.text,
        idempotencyKey: _key,
      ), _services.session.activeHospitalId ?? 0);
      return t.advReceived;
    }
    if (_action == _Action.adjust) {
      await extras.applyAdvance((
        invoiceId: _billId!,
        amount: amount,
        idempotencyKey: _key,
      ));
      return t.advAdjusted;
    }
    await extras.refundAdvance((
      accountId: widget.account!.id,
      amount: amount,
      method: _method,
      reason: _text.text,
      idempotencyKey: _key,
    ));
    return t.advRefunded;
  }

  Future<void> submit() async {
    final t = context.l10n;
    final amount = normalizeAmount(_amount.text);
    final problem = _problem(t, amount);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final message = await _send(t, amount!);
      if (mounted) Navigator.of(context).pop(message);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final account = widget.account;
    final bill = _bills.where((b) => b.id == _billId).firstOrNull;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        if (_action == _Action.deposit)
          RecordPicker<PatientSummary>(
            key: const ValueKey('adv-patient'),
            hint: t.billingPatientSearchHint,
            search: _services.billing.searchPatients,
            selected: _patient,
            minChars: 2,
            title: (p) => p.name,
            subtitle: patientSubtitle,
            onSelected: (p) => setState(() => _patient = p),
          )
        else if (account != null)
          Text(
            t.advAccountLine(
              account.patientName,
              formatRupees(account.balance),
            ),
            style: AppTypography.body(),
          ),
        if (_action == _Action.adjust) ...[
          gap(),
          DropdownButtonFormField<int>(
            key: const ValueKey('adv-bill'),
            initialValue: _billId,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: '${t.advBill} *',
              helperText: bill == null
                  ? null
                  : t.advDueOnBill(formatRupees(bill.balanceDue)),
            ),
            hint: Text(_bills.isEmpty ? t.advNoBills : t.reqChoose),
            items: [
              for (final b in _bills)
                DropdownMenuItem(
                  value: b.id,
                  child: Text(
                    t.advBillOption(
                      b.invoiceNumber ?? '#${b.id}',
                      formatRupees(b.balanceDue),
                    ),
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _billId = v),
          ),
        ],
        gap(),
        HmsTextField(
          key: const ValueKey('adv-amount'),
          label: t.advAmount,
          controller: _amount,
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        if (_action != _Action.adjust) ...[
          gap(),
          DropdownButtonFormField<String>(
            key: const ValueKey('adv-method'),
            initialValue: _method,
            isExpanded: true,
            decoration: InputDecoration(
              labelText:
                  '${_action == _Action.refund ? t.advPaidBackBy : t.advReceivedBy} *',
            ),
            items: [
              for (final m in paymentMethods)
                DropdownMenuItem(
                  value: m,
                  child: Text(paymentMethodLabel(t, m)),
                ),
            ],
            onChanged: (v) => setState(() => _method = v ?? _method),
          ),
        ],
        if (_action == _Action.deposit) ...[
          gap(),
          HmsTextField(
            key: const ValueKey('adv-text'),
            label: t.advReference,
            controller: _text,
            placeholder: t.advReferenceHint,
          ),
        ],
        if (_action == _Action.refund) ...[
          gap(),
          HmsTextField(
            key: const ValueKey('adv-text'),
            label: t.invReason,
            controller: _text,
            required: true,
            placeholder: t.advReasonHint,
          ),
        ],
      ],
    );
  }
}
