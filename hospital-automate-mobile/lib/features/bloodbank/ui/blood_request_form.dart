import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/record_picker.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/data/doctor_models.dart' show PatientSummary;
import '../../laboratory/ui/lab_new_order_screen.dart' show patientSubtitle;
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/blood_bank_repository.dart';

String bloodComponentLabel(AppLocalizations t, String component) =>
    switch (component) {
      'Whole Blood' => t.bbCompWhole,
      'Packed Red Cells' => t.bbCompPrbc,
      'Platelets' => t.bbCompPlatelets,
      'Fresh Frozen Plasma' => t.bbCompFfp,
      'Cryoprecipitate' => t.bbCompCryo,
      _ => component,
    };

/// Web "New blood request" / "Edit blood request". True when saved.
Future<bool?> showBloodRequestForm(
  BuildContext context, {
  BloodRequest? editing,
}) {
  final t = context.l10n;
  final form = GlobalKey<_BloodRequestFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<bool>(
    context,
    title: editing == null ? t.bbNewTitle : t.bbEditTitle,
    body: _BloodRequestForm(key: form, editing: editing, saving: saving),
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
          key: const ValueKey('bb-save'),
          label: editing == null ? t.bbCreate : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _BloodRequestForm extends StatefulWidget {
  const _BloodRequestForm({
    super.key,
    required this.editing,
    required this.saving,
  });

  final BloodRequest? editing;
  final ValueNotifier<bool> saving;

  @override
  State<_BloodRequestForm> createState() => _BloodRequestFormState();
}

class _BloodRequestFormState extends State<_BloodRequestForm> {
  late final _services = AppScope.read(context);
  late final BloodRequest? _r = widget.editing;
  late PatientSummary? _patient = _r == null
      ? null
      : PatientSummary(id: _r.patientId, name: _r.patientName);
  late String? _group = _r?.bloodGroup;
  late String _component = _r?.component ?? bloodComponents.first;
  late final _units = TextEditingController(text: '${_r?.units ?? 1}');
  String? _error;

  @override
  void dispose() {
    _units.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final units = int.tryParse(_units.text.trim()) ?? 0;
    if (_patient == null || _group == null || units < 1) {
      setState(() => _error = t.bbNeedFields);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      await _services.bloodBank.saveRequest(
        BloodRequestDraft(
          patientId: _patient!.id,
          bloodGroup: _group!,
          component: _component,
          units: units,
        ),
        _services.session.activeHospitalId ?? 0,
        id: _r?.id,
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
    final component = _component;
    Widget gap() => const SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap(),
        ],
        RecordPicker<PatientSummary>(
          key: const ValueKey('bb-patient'),
          hint: t.billingPatientSearchHint,
          search: _services.billing.searchPatients,
          selected: _patient,
          minChars: 2,
          title: (p) => p.name,
          subtitle: patientSubtitle,
          onSelected: (p) => setState(() => _patient = p),
        ),
        gap(),
        DropdownButtonFormField<String>(
          key: const ValueKey('bb-group'),
          initialValue: _group,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.bbBloodGroup} *'),
          hint: Text(t.reqChoose),
          items: [
            for (final g in bloodGroups)
              DropdownMenuItem(value: g, child: Text(g)),
          ],
          onChanged: (v) => setState(() => _group = v),
        ),
        gap(),
        HmsTextField(
          key: const ValueKey('bb-units'),
          label: t.bbUnitsLabel,
          controller: _units,
          required: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap(),
        DropdownButtonFormField<String>(
          key: const ValueKey('bb-component'),
          initialValue: component,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.bbComponent} *'),
          items: [
            for (final c in bloodComponents)
              DropdownMenuItem(
                value: c,
                child: Text(bloodComponentLabel(t, c)),
              ),
            if (!bloodComponents.contains(component))
              DropdownMenuItem(value: component, child: Text(component)),
          ],
          onChanged: (v) => setState(() => _component = v ?? _component),
        ),
      ],
    );
  }
}
