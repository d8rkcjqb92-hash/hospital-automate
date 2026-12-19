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
import '../../doctor/data/doctor_models.dart';
import '../../doctors/data/directory_repository.dart';
import '../../patient/data/record_models.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/pharmacy_models.dart';

/// Roles that transcribe and verify paper prescriptions (web
/// TRANSCRIBE_ROLES; the server enforces it).
const transcribeRoles = {'Admin', 'Pharmacist'};

/// A patient lookup needs this many characters (web LOOKUP_MIN_CHARS).
const _lookupMinChars = 3;

/// Web TranscribeDialog (F13). Returns the saved prescription (Pending
/// Verification), or null when closed.
Future<Prescription?> showTranscribeForm(BuildContext context) async {
  final t = context.l10n;
  final services = AppScope.read(context);
  List<DirectoryDoctor> doctors;
  try {
    doctors = await services.directory.doctors();
  } on Object {
    // A hospital doctor cannot be chosen then; an outside one still can.
    doctors = const [];
  }
  if (!context.mounted) return null;
  final form = GlobalKey<_TranscribeFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<Prescription>(
    context,
    title: t.phTranscribe,
    description: t.phTranscribeIntro,
    body: _TranscribeForm(key: form, doctors: doctors, saving: saving),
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
          key: const ValueKey('tp-save'),
          label: t.phTranscribeSave,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

/// One medicine line's text fields.
class _Line {
  final name = TextEditingController();
  final dose = TextEditingController();
  final frequency = TextEditingController();
  final duration = TextEditingController();
  final instructions = TextEditingController();
  final quantity = TextEditingController(text: '1');

  PaperLine get value => PaperLine(
    name: name.text,
    dosage: dose.text,
    frequency: frequency.text,
    duration: duration.text,
    instructions: instructions.text,
    quantity: int.tryParse(quantity.text.trim()) ?? 1,
  );

  void dispose() {
    for (final c in [name, dose, frequency, duration, instructions, quantity]) {
      c.dispose();
    }
  }
}

class _TranscribeForm extends StatefulWidget {
  const _TranscribeForm({
    super.key,
    required this.doctors,
    required this.saving,
  });

  final List<DirectoryDoctor> doctors;
  final ValueNotifier<bool> saving;

  @override
  State<_TranscribeForm> createState() => _TranscribeFormState();
}

class _TranscribeFormState extends State<_TranscribeForm> {
  final _search = TextEditingController();
  final _prescriber = TextEditingController();
  final _registration = TextEditingController();
  final List<_Line> _lines = [_Line()];
  List<PatientSummary>? _matches;
  PatientSummary? _patient;
  bool _outside = true;
  int? _doctorId;
  DateTime _paperDate = DateUtils.dateOnly(DateTime.now());
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    _prescriber.dispose();
    _registration.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _find() async {
    final t = context.l10n;
    final query = _search.text.trim();
    if (query.length < _lookupMinChars) {
      setState(() => _error = t.phTpMinChars);
      return;
    }
    try {
      final rows = await AppScope.read(context).pharmacy.lookupPatients(query);
      if (mounted) {
        setState(() {
          _matches = rows;
          _error = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, e));
    }
  }

  String? _problem(AppLocalizations t) {
    if (_patient == null) return t.phTpNeedPatient;
    if (_outside &&
        (_prescriber.text.trim().isEmpty ||
            _registration.text.trim().isEmpty)) {
      return t.phTpNeedPrescriber;
    }
    if (!_outside && _doctorId == null) return t.phTpNeedDoctor;
    if (_lines.every((l) => l.name.text.trim().isEmpty)) {
      return t.phTpNeedMedicine;
    }
    return null;
  }

  Future<void> submit() async {
    final t = context.l10n;
    final problem = _problem(t);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return;
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await services.pharmacy.transcribe(
        PaperPrescriptionDraft(
          patientId: _patient!.id,
          doctorId: _outside ? null : _doctorId,
          prescriberName: _prescriber.text,
          prescriberRegistration: _registration.text,
          paperDate: _paperDate,
          lines: [
            for (final line in _lines)
              if (line.name.text.trim().isNotEmpty) line.value,
          ],
        ),
        hospitalId,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (e) {
      if (mounted) {
        setState(() => _error = t.phTpNotSaved(bookingErrorMessage(t, e)));
      }
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _paperDate,
      firstDate: DateTime(today.year - 1),
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => _paperDate = picked);
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    bool required = false,
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
    child: HmsTextField(
      key: ValueKey(key),
      label: label,
      controller: controller,
      required: required,
      keyboardType: number ? TextInputType.number : null,
      inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
    ),
  );

  Widget _patientPart(AppLocalizations t) {
    final patient = _patient;
    if (patient != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              [
                patient.name,
                if (patient.age != null) t.ageYears('${patient.age}'),
                ?patient.gender,
                ?patient.phone,
              ].join(' · '),
              style: AppTypography.body(weight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _patient = null),
            child: Text(t.phTpChange),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field('tp-patient-search', t.phTpFindHint, _search),
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            key: const ValueKey('tp-find'),
            label: t.phTpFind,
            icon: LucideIcons.search,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: _find,
          ),
        ),
        for (final m in _matches ?? const <PatientSummary>[])
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(m.name),
            subtitle: Text(
              [
                ?m.uhid,
                if (m.age != null) t.ageYears('${m.age}'),
                ?m.phone,
              ].join(' · '),
            ),
            onTap: () => setState(() {
              _patient = m;
              _matches = null;
            }),
          ),
      ],
    );
  }

  Widget _prescriberPart(AppLocalizations t) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<bool>(
        key: const ValueKey('tp-outside'),
        initialValue: _outside,
        isExpanded: true,
        items: [
          DropdownMenuItem(value: true, child: Text(t.phTpOutside)),
          DropdownMenuItem(value: false, child: Text(t.phTpStaff)),
        ],
        onChanged: (v) => setState(() => _outside = v ?? _outside),
      ),
      const SizedBox(height: AppSpacing.x3),
      if (_outside) ...[
        _field('tp-prescriber', t.phTpDoctorName, _prescriber, required: true),
        _field(
          'tp-registration',
          t.phTpRegistration,
          _registration,
          required: true,
        ),
      ] else
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x2),
          child: DropdownButtonFormField<int>(
            key: const ValueKey('tp-doctor'),
            initialValue: _doctorId,
            isExpanded: true,
            decoration: InputDecoration(labelText: '${t.phTpDoctor} *'),
            hint: Text(t.phTpChooseDoctor),
            items: [
              for (final d in widget.doctors)
                DropdownMenuItem(value: d.id, child: Text(d.name)),
            ],
            onChanged: (id) => setState(() => _doctorId = id),
          ),
        ),
      HmsButton(
        key: const ValueKey('tp-date'),
        label: t.phTpPaperDate(formatDay(t, _paperDate)),
        icon: LucideIcons.calendarDays,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: _pickDate,
      ),
    ],
  );

  List<Widget> _lineParts(AppLocalizations t) => [
    for (final (i, line) in _lines.indexed) ...[
      _field('tp-line-$i-name', t.phTpMedicine, line.name, required: true),
      _field('tp-line-$i-dose', t.phTpDose, line.dose),
      _field('tp-line-$i-frequency', t.phTpFrequency, line.frequency),
      _field('tp-line-$i-duration', t.phTpDuration, line.duration),
      _field('tp-line-$i-instructions', t.phTpInstructions, line.instructions),
      _field('tp-line-$i-qty', t.phTpQty, line.quantity, number: true),
      if (_lines.length > 1)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => setState(() => _lines.removeAt(i).dispose()),
            child: Text(t.phTpRemove),
          ),
        ),
      const Divider(),
    ],
  ];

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
        Text(t.phTpPatient, style: AppTypography.cardTitle()),
        const SizedBox(height: AppSpacing.x2),
        _patientPart(t),
        const SizedBox(height: AppSpacing.x4),
        Text(t.phTpSignedBy, style: AppTypography.cardTitle()),
        const SizedBox(height: AppSpacing.x2),
        _prescriberPart(t),
        const SizedBox(height: AppSpacing.x4),
        Text(t.phTpMedicines, style: AppTypography.cardTitle()),
        const SizedBox(height: AppSpacing.x2),
        ..._lineParts(t),
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            key: const ValueKey('tp-add-line'),
            label: t.phTpAddMedicine,
            icon: LucideIcons.plus,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: () => setState(() => _lines.add(_Line())),
          ),
        ),
      ],
    );
  }
}
