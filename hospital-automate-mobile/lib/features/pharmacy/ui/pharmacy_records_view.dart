import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/pharmacy_models.dart';

/// Of the pharmacy roles here, who takes returns and keeps the register
/// (web RETURN_ROLES: Admin, Hospital Manager, Pharmacist).
const _registerRoles = {'Pharmacist', 'Admin', 'Hospital Manager'};

/// Rows the web shows of the sales list (it keeps the newest 20).
const _shownSales = 20;

/// Web pharmacy "Medicine returns" (F5) and "Schedule H1 register" (P1-10).
class PharmacyRecordsView extends StatelessWidget {
  const PharmacyRecordsView({super.key});

  @override
  Widget build(BuildContext context) {
    final role = AppScope.read(context).session.state.activeRole;
    final keeps = _registerRoles.contains(role);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SaleReturns(canReturn: keeps),
        if (keeps) ...[
          const SizedBox(height: AppSpacing.x4),
          const _H1Register(),
        ],
      ],
    );
  }
}

class _SaleReturns extends StatefulWidget {
  const _SaleReturns({required this.canReturn});

  final bool canReturn;

  @override
  State<_SaleReturns> createState() => _SaleReturnsState();
}

class _SaleReturnsState extends State<_SaleReturns> {
  late final _repo = AppScope.read(context).pharmacy;
  late final RecordLoader<List<PharmacySale>> _loader = RecordLoader(
    _repo.sales,
  );
  String _search = '';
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

  Future<void> _return(PharmacySale sale) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final result = await _showReturnForm(context, sale);
    if (result == null || !mounted) return;
    final refund = result.invoiceRefund;
    final invoice = result.invoiceNumber;
    setState(
      () => _notice = refund != null && refund > 0 && invoice != null
          ? t.phReturnBillRefund(formatRupees(refund), invoice)
          : invoice != null
          ? t.phReturnOffBill(invoice)
          : t.phReturnRefund(formatRupees(result.refundAmount ?? 0)),
    );
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.phReturnsTitle,
            description: t.phReturnsHint,
            icon: LucideIcons.undo2,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_notice != null) ...[
                  HmsAlert(tone: AlertTone.success, title: _notice!),
                  const SizedBox(height: AppSpacing.x3),
                ],
                HmsSearchField(
                  key: const ValueKey('returns-search'),
                  hint: t.phReturnsSearch,
                  onChanged: (text) => setState(() => _search = text),
                ),
              ],
            ),
          ),
          RecordSection<List<PharmacySale>>(
            loader: _loader,
            builder: (context, sales) {
              final needle = _search.trim().toLowerCase();
              final shown = [
                for (final s in sales)
                  if (needle.isEmpty ||
                      '${s.patientName ?? ''} ${s.medicineName ?? ''} '
                              'SALE-${s.id}'
                          .toLowerCase()
                          .contains(needle))
                    s,
              ].take(_shownSales).toList();
              if (shown.isEmpty) {
                return HmsEmptyState(compact: true, title: t.phNoSales);
              }
              return HmsDividedColumn(
                children: [for (final s in shown) _row(t, s)],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, PharmacySale s) {
    final returned = s.returnedQuantity ?? 0;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SALE-${s.id} · ${s.medicineName ?? '—'}',
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                if (s.substitutedFor != null)
                  Text(
                    t.phInsteadOf(s.substitutedFor!),
                    style: AppTypography.small(color: AppColors.onCardMuted),
                  ),
                Text(
                  [
                    ?s.patientName,
                    t.phSaleLine('${s.quantity}', '$returned'),
                  ].join(' · '),
                  style: AppTypography.small(),
                ),
              ],
            ),
          ),
          if (widget.canReturn && s.quantity > returned)
            HmsButton(
              key: ValueKey('sale-return-${s.id}'),
              label: t.phReturn,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: () => _return(s),
            ),
        ],
      ),
    );
  }
}

Future<SaleReturnResult?> _showReturnForm(
  BuildContext context,
  PharmacySale sale,
) {
  final t = context.l10n;
  final form = GlobalKey<_ReturnFormState>();
  final saving = ValueNotifier(false);
  final left = sale.quantity - (sale.returnedQuantity ?? 0);
  return showHmsModal<SaleReturnResult>(
    context,
    title: t.phReturnTitle,
    description: t.phReturnUpTo(
      sale.medicineName ?? '—',
      sale.patientName ?? '—',
      '$left',
    ),
    body: _ReturnForm(key: form, sale: sale, left: left, saving: saving),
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
          key: const ValueKey('return-save'),
          label: t.phRecordReturn,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _ReturnForm extends StatefulWidget {
  const _ReturnForm({
    super.key,
    required this.sale,
    required this.left,
    required this.saving,
  });

  final PharmacySale sale;
  final int left;
  final ValueNotifier<bool> saving;

  @override
  State<_ReturnForm> createState() => _ReturnFormState();
}

class _ReturnFormState extends State<_ReturnForm> {
  final _qty = TextEditingController();
  final _reason = TextEditingController();
  bool _restock = false;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final quantity = int.tryParse(_qty.text.trim());
    final problem = quantity == null || quantity < 1 || quantity > widget.left
        ? t.phReturnQtyRange('${widget.left}')
        : _reason.text.trim().isEmpty
        ? t.phReturnReasonRequired
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final result = await AppScope.read(context).pharmacy.returnSale(
        widget.sale.id,
        quantity: quantity!,
        reason: _reason.text,
        restock: _restock,
      );
      if (mounted) Navigator.of(context).pop(result);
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
          key: const ValueKey('return-qty'),
          label: t.phReturnQty,
          controller: _qty,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('return-reason'),
          label: t.phReturnReason,
          controller: _reason,
          required: true,
          placeholder: t.phReturnReasonHint,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AppSpacing.x2),
        CheckboxListTile(
          key: const ValueKey('return-restock'),
          value: _restock,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(t.phReturnRestock, style: AppTypography.small()),
          onChanged: (v) => setState(() => _restock = v ?? false),
        ),
      ],
    );
  }
}

class _H1Register extends StatefulWidget {
  const _H1Register();

  @override
  State<_H1Register> createState() => _H1RegisterState();
}

class _H1RegisterState extends State<_H1Register> {
  late final _services = AppScope.read(context);

  /// The web default: the first of this month to today.
  late DateTime _to = DateUtils.dateOnly(DateTime.now());
  late DateTime _from = DateTime(_to.year, _to.month);
  late final RecordLoader<List<H1RegisterRow>> _loader = RecordLoader(
    () => _services.pharmacy.h1Register(
      _services.session.activeHospitalId ?? 0,
      from: _from,
      to: _to,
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

  Future<void> _pick({required bool from}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: from ? _from : _to,
      firstDate: from ? DateTime(_to.year - 3) : _from,
      lastDate: from ? _to : DateUtils.dateOnly(DateTime.now()),
    );
    if (picked == null || !mounted) return;
    setState(() => from ? _from = picked : _to = picked);
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      key: const ValueKey('h1-register'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.phH1Title,
            description: t.phH1Hint,
            icon: LucideIcons.bookLock,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: [
                HmsButton(
                  label: t.phH1From(formatDay(t, _from)),
                  icon: LucideIcons.calendarDays,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: () => _pick(from: true),
                ),
                HmsButton(
                  label: t.phH1To(formatDay(t, _to)),
                  icon: LucideIcons.calendarDays,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: () => _pick(from: false),
                ),
              ],
            ),
          ),
          RecordSection<List<H1RegisterRow>>(
            loader: _loader,
            builder: (context, rows) => rows.isEmpty
                ? HmsEmptyState(compact: true, title: t.phH1None)
                : HmsDividedColumn(
                    children: [
                      for (final r in rows)
                        Padding(
                          padding: AppSpacing.cardRow,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.phH1Medicine(r.medicine, r.schedule),
                                style: AppTypography.body(
                                  weight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                t.phH1Line(
                                  r.date,
                                  [
                                    r.patient,
                                    r.patientUhid,
                                  ].where((v) => v.isNotEmpty).join(' '),
                                  [
                                    r.prescriber,
                                    r.prescriberRegistration,
                                  ].where((v) => v.isNotEmpty).join(' '),
                                ),
                                style: AppTypography.small(),
                              ),
                              Text(
                                t.phH1Batch(r.batch, '${r.quantity}', r.sale),
                                style: AppTypography.small(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
