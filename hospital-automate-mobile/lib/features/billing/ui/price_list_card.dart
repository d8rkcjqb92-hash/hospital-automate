import 'package:material_ui/material_ui.dart';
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
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/billing_extras.dart';
import '../data/billing_models.dart';

String priceCategoryLabel(AppLocalizations t, String category) =>
    switch (category) {
      'consultation' => t.plCatConsultation,
      'laboratory' => t.plCatLaboratory,
      'imaging' => t.plCatImaging,
      'bed' => t.plCatBed,
      'inpatient' => t.plCatInpatient,
      'procedure' => t.plCatProcedure,
      'other' => t.plCatOther,
      _ => category,
    };

/// Web PriceList card (B-4): prices in force today. Billing staff read it;
/// an Admin or Hospital Manager adds a price or retires one. A price is
/// never edited: a new price for the same service closes the old one.
class PriceListCard extends StatefulWidget {
  const PriceListCard({super.key});

  @override
  State<PriceListCard> createState() => _PriceListCardState();
}

class _PriceListCardState extends State<PriceListCard> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<PriceEntry>> _loader = RecordLoader(
    () =>
        _services.billingExtras.prices(_services.session.activeHospitalId ?? 0),
  );
  late final bool _canManage = pricingRoles.contains(
    _services.session.state.activeRole,
  );
  bool _open = false;
  ({String text, bool failed})? _notice;

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _open = !_open);
    if (_open && _loader.data == null) _loader.load();
  }

  void _say(String text, {bool failed = false}) =>
      setState(() => _notice = (text: text, failed: failed));

  Future<void> _add() async {
    setState(() => _notice = null);
    final added = await _showPriceForm(context);
    if (added != true || !mounted) return;
    _say(context.l10n.plAdded);
    await _loader.load();
  }

  Future<void> _retire(PriceEntry row) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final ok = await showHmsConfirm(
      context,
      title: t.plRetireTitle(row.name),
      message: t.plRetireMsg,
      confirmLabel: t.plRetirePrice,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _services.billingExtras.retirePrice(row.id);
      if (!mounted) return;
      _say(t.plRetired);
      await _loader.load();
    } on Object catch (error) {
      if (mounted) _say(bookingErrorMessage(t, error), failed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.plTitle, icon: LucideIcons.tag),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.plIntro, style: AppTypography.small()),
                const SizedBox(height: AppSpacing.x3),
                Wrap(
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  children: [
                    HmsButton(
                      key: const ValueKey('price-toggle'),
                      label: _open ? t.plHide : t.plShow,
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      onPressed: _toggle,
                    ),
                    if (_open && _canManage)
                      HmsButton(
                        key: const ValueKey('price-add'),
                        label: t.plAdd,
                        icon: LucideIcons.plus,
                        size: HmsButtonSize.small,
                        surface: HmsSurface.card,
                        onPressed: _add,
                      ),
                  ],
                ),
                if (_notice case final notice?) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(
                    tone: notice.failed ? AlertTone.danger : AlertTone.success,
                    title: notice.text,
                  ),
                ],
                const SizedBox(height: AppSpacing.x2),
              ],
            ),
          ),
          if (_open)
            RecordSection<List<PriceEntry>>(
              loader: _loader,
              skeletons: 1,
              builder: (context, rows) => rows.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.x4),
                      child: Text(t.plNone, style: AppTypography.small()),
                    )
                  : HmsDividedColumn(
                      children: [for (final r in rows) _row(t, r)],
                    ),
            ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, PriceEntry r) {
    final who = r.doctorName.isNotEmpty
        ? r.doctorName
        : r.appliesTo.isNotEmpty
        ? r.appliesTo
        : t.plForAll;
    return Padding(
      padding: AppSpacing.cardRow,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r.name} (${r.code})',
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  formatRupees(r.unitPrice),
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  t.plRowLine(
                    priceCategoryLabel(t, r.category),
                    who,
                    _percent(r.taxRate),
                    formatDay(t, r.effectiveFrom),
                  ),
                  style: AppTypography.small(),
                ),
              ],
            ),
          ),
          if (_canManage)
            HmsButton(
              key: ValueKey('price-retire-${r.id}'),
              label: t.plRetire,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.danger,
              surface: HmsSurface.card,
              onPressed: () => _retire(r),
            ),
        ],
      ),
    );
  }
}

String _percent(double rate) => rate == rate.roundToDouble()
    ? rate.toStringAsFixed(0)
    : rate.toStringAsFixed(2);

/// Web "Add a price". True when added.
Future<bool?> _showPriceForm(BuildContext context) {
  final t = context.l10n;
  final form = GlobalKey<_PriceFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: t.plAdd,
    body: _PriceForm(key: form, saving: saving),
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
          key: const ValueKey('price-save'),
          label: t.plAddPrice,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _PriceForm extends StatefulWidget {
  const _PriceForm({super.key, required this.saving});

  final ValueNotifier<bool> saving;

  @override
  State<_PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends State<_PriceForm> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _appliesTo = TextEditingController();
  final _price = TextEditingController();
  final _tax = TextEditingController(text: '0');
  String _category = priceCategories.first;
  String? _error;

  @override
  void dispose() {
    for (final c in [_code, _name, _appliesTo, _price, _tax]) {
      c.dispose();
    }
    super.dispose();
  }

  String _hint(AppLocalizations t) => switch (_category) {
    'consultation' => t.plHintConsultation,
    'laboratory' => t.plHintLaboratory,
    'imaging' => t.plHintImaging,
    'bed' => t.plHintBed,
    _ => t.plOptional,
  };

  Future<void> submit() async {
    final t = context.l10n;
    final price = normalizeAmount(_price.text);
    final tax = normalizeAmountOrZero(_tax.text);
    final problem =
        _code.text.trim().isEmpty || _name.text.trim().isEmpty || price == null
        ? t.plNeed
        : tax == null || amountInPaise(tax) > 100 * 100
        ? t.plGstInvalid
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    final services = AppScope.read(context);
    widget.saving.value = true;
    try {
      await services.billingExtras.addPrice(
        PriceDraft(
          category: _category,
          code: _code.text,
          name: _name.text,
          appliesTo: _appliesTo.text,
          unitPrice: price!,
          taxRate: tax!,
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
        DropdownButtonFormField<String>(
          key: const ValueKey('price-category'),
          initialValue: _category,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.category} *'),
          items: [
            for (final c in priceCategories)
              DropdownMenuItem(value: c, child: Text(priceCategoryLabel(t, c))),
          ],
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('price-code'),
          label: t.plCode,
          controller: _code,
          required: true,
          placeholder: 'CON-OPD',
          maxLength: 40,
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('price-name'),
          label: t.plName,
          controller: _name,
          required: true,
          placeholder: t.plNameHint,
          maxLength: 150,
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('price-applies'),
          label: t.plAppliesTo,
          controller: _appliesTo,
          hint: _hint(t),
          maxLength: 150,
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('price-amount'),
          label: t.plPrice,
          controller: _price,
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('price-gst'),
          label: t.plGst,
          controller: _tax,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }
}
