import 'package:material_ui/material_ui.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart' show RecordSection;
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/emergency_models.dart';
import '../data/er_care_repository.dart';

/// Statuses the web offers Order and Medicine in (Emergency.jsx IN_CARE).
const erInCareStatuses = {
  ErStatus.underConsultation,
  ErStatus.investigations,
  ErStatus.treatment,
  ErStatus.observation,
};

String _orderTypeLabel(AppLocalizations t, String type) => switch (type) {
  'Lab' => t.ercOrderLab,
  'Imaging' => t.ercOrderImaging,
  'Medication' => t.ercOrderMedication,
  'Procedure' => t.ercOrderProcedure,
  'Consultation' => t.ercOrderConsult,
  _ => type,
};

/// Web "Add order". True when added.
Future<bool> showErOrderSheet(BuildContext context, EmergencyVisit visit) =>
    _showErSheet(
      context,
      title: context.l10n.ercAddOrder,
      visit: visit,
      saveLabel: context.l10n.ercAddOrder,
      body: (form, saving) =>
          _OrderForm(key: form, visit: visit, saving: saving),
    );

/// Web "Prescribe medicine". True when prescribed.
Future<bool> showErMedicationSheet(
  BuildContext context,
  EmergencyVisit visit,
) => _showErSheet(
  context,
  title: context.l10n.ercPrescribe,
  visit: visit,
  saveLabel: context.l10n.ercPrescribeAction,
  body: (form, saving) =>
      _MedicationForm(key: form, visit: visit, saving: saving),
);

abstract class _ErFormState<T extends StatefulWidget> extends State<T> {
  Future<void> submit();
}

Future<bool> _showErSheet(
  BuildContext context, {
  required String title,
  required EmergencyVisit visit,
  required String saveLabel,
  required Widget Function(
    GlobalKey<_ErFormState> form,
    ValueNotifier<bool> saving,
  )
  body,
}) async {
  final t = context.l10n;
  final form = GlobalKey<_ErFormState>();
  final saving = ValueNotifier(false);
  final saved = await showHmsModal<bool>(
    context,
    title: title,
    description: [?visit.patientName, ?visit.visitNumber].join(' · '),
    body: body(form, saving),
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
          key: const ValueKey('erc-save'),
          label: saveLabel,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
  return saved == true;
}

/// "Ordered by" / "Prescribed by": the hospital's doctors, or not specified.
class _DoctorChoice extends StatefulWidget {
  const _DoctorChoice({
    required this.fieldKey,
    required this.label,
    required this.onChanged,
  });

  final String fieldKey;
  final String label;
  final ValueChanged<int?> onChanged;

  @override
  State<_DoctorChoice> createState() => _DoctorChoiceState();
}

class _DoctorChoiceState extends State<_DoctorChoice> {
  List<DoctorOption> _doctors = const [];
  int? _value;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final doctors = await AppScope.read(context).emergency.doctors();
      if (mounted) setState(() => _doctors = doctors);
    } on Object {
      // Like the web, an unreadable list leaves only "Not specified".
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return DropdownButtonFormField<int?>(
      key: ValueKey(widget.fieldKey),
      initialValue: _value,
      isExpanded: true,
      decoration: InputDecoration(labelText: widget.label),
      items: [
        DropdownMenuItem(value: null, child: Text(t.ercNotSpecified)),
        for (final d in _doctors)
          DropdownMenuItem(
            value: d.id,
            child: Text(
              d.specialty == null ? d.name : '${d.name} — ${d.specialty}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: (v) {
        setState(() => _value = v);
        widget.onChanged(v);
      },
    );
  }
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({super.key, required this.visit, required this.saving});

  final EmergencyVisit visit;
  final ValueNotifier<bool> saving;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends _ErFormState<_OrderForm> {
  final _description = TextEditingController();
  String _type = erOrderTypes.first;
  int? _by;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Future<void> submit() async {
    final t = context.l10n;
    if (_description.text.trim().isEmpty) {
      setState(() => _error = t.ercNeedOrder);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await AppScope.read(context).erCare.addOrder(
        widget.visit.id,
        orderType: _type,
        description: _description.text,
        orderedBy: _by,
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
    const gap = SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        DropdownButtonFormField<String>(
          key: const ValueKey('erc-order-type'),
          initialValue: _type,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.ercOrderType} *'),
          items: [
            for (final type in erOrderTypes)
              DropdownMenuItem(
                value: type,
                child: Text(_orderTypeLabel(t, type)),
              ),
          ],
          onChanged: (v) => setState(() => _type = v ?? _type),
        ),
        gap,
        HmsTextField(
          key: const ValueKey('erc-order-description'),
          label: t.ercDescription,
          controller: _description,
          required: true,
          keyboardType: TextInputType.multiline,
        ),
        gap,
        _DoctorChoice(
          fieldKey: 'erc-ordered-by',
          label: t.ercOrderedBy,
          onChanged: (v) => _by = v,
        ),
      ],
    );
  }
}

class _MedicationForm extends StatefulWidget {
  const _MedicationForm({super.key, required this.visit, required this.saving});

  final EmergencyVisit visit;
  final ValueNotifier<bool> saving;

  @override
  State<_MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends _ErFormState<_MedicationForm> {
  final _name = TextEditingController();
  final _dose = TextEditingController();
  final _frequency = TextEditingController();
  final _duration = TextEditingController();
  String _route = erRoutes.first;
  int? _by;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _dose, _frequency, _duration]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Future<void> submit() async {
    final t = context.l10n;
    if ([_name, _dose, _frequency].any((c) => c.text.trim().isEmpty)) {
      setState(() => _error = t.ercNeedMed);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await AppScope.read(context).erCare.addMedication(
        widget.visit.id,
        ErMedicationDraft(
          name: _name.text,
          dose: _dose.text,
          route: _route,
          frequency: _frequency.text,
          duration: _duration.text,
          prescribedBy: _by,
        ),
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
    const gap = SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        HmsTextField(
          key: const ValueKey('erc-med-name'),
          label: t.ercMedicine,
          controller: _name,
          required: true,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('erc-med-dose'),
          label: t.ercDose,
          controller: _dose,
          required: true,
        ),
        gap,
        DropdownButtonFormField<String>(
          key: const ValueKey('erc-med-route'),
          initialValue: _route,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.ercRoute} *'),
          items: [
            for (final r in erRoutes)
              DropdownMenuItem(value: r, child: Text(r)),
          ],
          onChanged: (v) => setState(() => _route = v ?? _route),
        ),
        gap,
        HmsTextField(
          key: const ValueKey('erc-med-frequency'),
          label: t.ercFrequency,
          controller: _frequency,
          required: true,
          hint: t.ercFrequencyHint,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('erc-med-duration'),
          label: t.ercDuration,
          controller: _duration,
          hint: t.ercDurationHint,
        ),
        gap,
        _DoctorChoice(
          fieldKey: 'erc-prescribed-by',
          label: t.ercPrescribedBy,
          onChanged: (v) => _by = v,
        ),
      ],
    );
  }
}

/// Web ChargeSlipPanel, on screen (printing is not ported).
Future<void> showErChargeSlip(BuildContext context, EmergencyVisit visit) {
  final t = context.l10n;
  return showHmsModal<void>(
    context,
    title: t.ercChargeSlip,
    description: [?visit.patientName, ?visit.visitNumber].join(' · '),
    body: _ChargeSlip(visitId: visit.id),
    actions: (dialogContext) => [
      HmsButton(
        key: const ValueKey('erc-slip-close'),
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
    ],
  );
}

/// Owns its loader, so it lives exactly as long as the sheet.
class _ChargeSlip extends StatefulWidget {
  const _ChargeSlip({required this.visitId});

  final int visitId;

  @override
  State<_ChargeSlip> createState() => _ChargeSlipState();
}

class _ChargeSlipState extends State<_ChargeSlip> {
  late final RecordLoader<List<ErChargeLine>> _loader = RecordLoader(
    () => AppScope.read(context).erCare.chargeSlip(widget.visitId),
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
    return RecordSection<List<ErChargeLine>>(
      loader: _loader,
      builder: (context, lines) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lines.isEmpty)
            HmsEmptyState(compact: true, title: t.ercNothingCharged),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.x1),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${line.kind}: ${line.description}',
                      style: AppTypography.small(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x2),
                  Text(line.status, style: AppTypography.small()),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.x3),
          Text(t.ercPricesNote, style: AppTypography.caption()),
        ],
      ),
    );
  }
}
