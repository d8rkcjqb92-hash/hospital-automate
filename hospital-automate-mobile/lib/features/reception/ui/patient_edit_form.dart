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
import '../../patient/data/json_read.dart' show isoDay;
import '../data/patient_record.dart';
import 'appointment_form.dart' show bookingErrorMessage;

String problemText(AppLocalizations t, PatientProblem p) => switch (p) {
  PatientProblem.nameRequired => t.ptErrName,
  PatientProblem.ageRange => t.ptErrAge,
  PatientProblem.genderRequired => t.ptErrGender,
  PatientProblem.phoneDigits ||
  PatientProblem.emergencyPhoneDigits => t.ptErrPhone,
  PatientProblem.emergencyPhoneMissing => t.ptErrEmergencyPhone,
  PatientProblem.pincode => t.ptErrPincode,
  PatientProblem.idLast4 => t.ptErrIdLast4,
  PatientProblem.idTypeMissing => t.ptErrIdType,
  PatientProblem.payerNameMissing => t.ptErrPayerName,
};

/// Fields kept under "More details (optional)" (opened when one is wrong).
const _moreFields = {
  PatientField.dateOfBirth,
  PatientField.maritalStatus,
  PatientField.addressLine,
  PatientField.city,
  PatientField.district,
  PatientField.state,
  PatientField.pincode,
  PatientField.idType,
  PatientField.idLast4,
  PatientField.payerType,
  PatientField.payerName,
  PatientField.policyNumber,
};

/// Web Patients "Edit patient": every field of [record]. Returns the saved
/// record, or null when closed.
Future<PatientRecord?> showPatientEditForm(
  BuildContext context,
  PatientRecord record,
) {
  final t = context.l10n;
  final form = GlobalKey<_PatientFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<PatientRecord>(
    context,
    title: t.ptEditTitle,
    body: _PatientForm(key: form, record: record, saving: saving),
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
          key: const ValueKey('pf-save'),
          label: t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _PatientForm extends StatefulWidget {
  const _PatientForm({super.key, required this.record, required this.saving});

  final PatientRecord record;
  final ValueNotifier<bool> saving;

  @override
  State<_PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends State<_PatientForm> {
  /// Text fields; the choices (gender, marital status, ID type, payer) and
  /// the date of birth live in [_choices].
  static const _textFields = [
    PatientField.name,
    PatientField.age,
    PatientField.phone,
    PatientField.condition,
    PatientField.emergencyName,
    PatientField.emergencyRelation,
    PatientField.emergencyPhone,
    PatientField.addressLine,
    PatientField.city,
    PatientField.district,
    PatientField.state,
    PatientField.pincode,
    PatientField.idLast4,
    PatientField.payerName,
    PatientField.policyNumber,
  ];

  late final Map<String, TextEditingController> _text = {
    for (final f in _textFields)
      f: TextEditingController(text: widget.record[f]),
  };
  late final Map<String, String> _choices = {
    for (final f in const [
      PatientField.gender,
      PatientField.maritalStatus,
      PatientField.idType,
      PatientField.payerType,
      PatientField.dateOfBirth,
    ])
      f: widget.record[f],
  };
  Map<String, PatientProblem> _problems = const {};
  bool _moreOpen = false;
  String? _serverError;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  PatientRecord get _edited => widget.record.copyWith({
    for (final MapEntry(:key, :value) in _text.entries) key: value.text,
    ..._choices,
  });

  Future<void> submit() async {
    final t = context.l10n;
    final edited = _edited;
    final problems = checkPatient(edited);
    setState(() {
      _problems = problems;
      _serverError = null;
      if (problems.keys.any(_moreFields.contains)) _moreOpen = true;
    });
    if (problems.isNotEmpty) return;
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return;
    widget.saving.value = true;
    try {
      final saved = await services.reception.updatePatient(edited, hospitalId);
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _serverError = t.ptNotSaved(bookingErrorMessage(t, error)),
        );
      }
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  String? _error(AppLocalizations t, String field) {
    final p = _problems[field];
    return p == null ? null : problemText(t, p);
  }

  Widget _field(
    AppLocalizations t,
    String field,
    String label, {
    bool required = false,
    String? hint,
    String? placeholder,
    TextInputType? keyboard,
    int? maxLength,
    bool digitsOnly = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: HmsTextField(
      key: ValueKey('pf-$field'),
      label: label,
      controller: _text[field]!,
      required: required,
      hint: hint,
      placeholder: placeholder,
      error: _error(t, field),
      keyboardType: keyboard,
      maxLength: maxLength,
      inputFormatters: digitsOnly
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
    ),
  );

  Widget _choice(
    AppLocalizations t,
    String field,
    String label,
    List<(String, String)> options, {
    String? empty,
    bool required = false,
  }) {
    final current = _choices[field] ?? '';
    final values = {for (final (v, _) in options) v};
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: DropdownButtonFormField<String>(
        key: ValueKey('pf-$field'),
        initialValue: current,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          errorText: _error(t, field),
        ),
        items: [
          if (empty != null) DropdownMenuItem(value: '', child: Text(empty)),
          for (final (value, text) in options)
            DropdownMenuItem(value: value, child: Text(text)),
          // A stored value the list does not know stays choosable.
          if (current.isNotEmpty && !values.contains(current))
            DropdownMenuItem(value: current, child: Text(current)),
          if (empty == null && current.isEmpty)
            const DropdownMenuItem(value: '', child: Text('—')),
        ],
        onChanged: (v) => setState(() => _choices[field] = v ?? ''),
      ),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final current = DateTime.tryParse(_choices[PatientField.dateOfBirth]!);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 30, now.month, now.day),
      firstDate: DateTime(now.year - 130),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.input,
    );
    if (picked != null && mounted) {
      setState(() => _choices[PatientField.dateOfBirth] = isoDay(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    List<(String, String)> same(List<String> v) => [for (final x in v) (x, x)];
    final dob = _choices[PatientField.dateOfBirth]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_serverError != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _serverError!),
          const SizedBox(height: AppSpacing.x3),
        ],
        _field(
          t,
          PatientField.name,
          t.fullName,
          required: true,
          placeholder: t.ptNameHint,
        ),
        _field(
          t,
          PatientField.age,
          t.ageLabel,
          required: true,
          keyboard: TextInputType.number,
          maxLength: 3,
          digitsOnly: true,
        ),
        _choice(t, PatientField.gender, t.gender, [
          ('Male', t.genderMale),
          ('Female', t.genderFemale),
          ('Other', t.genderOther),
        ], required: true),
        _field(
          t,
          PatientField.phone,
          t.mobileNumber,
          required: true,
          hint: t.ptPhoneHint,
          keyboard: TextInputType.phone,
        ),
        _field(
          t,
          PatientField.condition,
          t.reasonForVisit,
          placeholder: t.ptConditionHint,
        ),
        const SizedBox(height: AppSpacing.x2),
        Text(t.ptEmergencySection, style: AppTypography.cardTitle()),
        const SizedBox(height: AppSpacing.x3),
        _field(t, PatientField.emergencyName, t.name, maxLength: 100),
        _field(
          t,
          PatientField.emergencyRelation,
          t.ptRelation,
          placeholder: t.ptRelationHint,
          maxLength: 50,
        ),
        _field(
          t,
          PatientField.emergencyPhone,
          t.ptPhone,
          keyboard: TextInputType.phone,
        ),
        ExpansionTile(
          key: ValueKey('pf-more-$_moreOpen'),
          initiallyExpanded: _moreOpen,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(top: AppSpacing.x2),
          title: Text(t.ptMoreDetails, style: AppTypography.cardTitle()),
          onExpansionChanged: (open) => _moreOpen = open,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x3),
              child: HmsButton(
                key: const ValueKey('pf-dob'),
                label:
                    '${t.dateOfBirth}: ${dob.isEmpty ? t.ptNotRecorded : dob}',
                icon: LucideIcons.calendarDays,
                variant: HmsButtonVariant.secondary,
                surface: HmsSurface.card,
                onPressed: _pickDob,
              ),
            ),
            _choice(
              t,
              PatientField.maritalStatus,
              t.ptMaritalStatus,
              same(maritalStatuses),
              empty: t.ptNotRecorded,
            ),
            _field(
              t,
              PatientField.addressLine,
              t.hospAddress,
              placeholder: t.ptAddressHint,
              maxLength: 200,
            ),
            _field(t, PatientField.city, t.ptCityVillage, maxLength: 80),
            _field(t, PatientField.district, t.ptDistrict, maxLength: 80),
            _field(t, PatientField.state, t.ptState, maxLength: 80),
            _field(
              t,
              PatientField.pincode,
              t.ptPincode,
              keyboard: TextInputType.number,
              maxLength: 6,
              digitsOnly: true,
            ),
            _choice(
              t,
              PatientField.idType,
              t.ptIdType,
              same(idTypes),
              empty: t.none,
            ),
            _field(
              t,
              PatientField.idLast4,
              t.ptIdLast4,
              hint: t.ptIdLast4Hint,
              maxLength: 4,
            ),
            _choice(
              t,
              PatientField.payerType,
              t.ptWhoPays,
              same(payerTypes),
              empty: t.ptNotRecorded,
            ),
            _field(t, PatientField.payerName, t.ptPayerName, maxLength: 120),
            _field(t, PatientField.policyNumber, t.ptPolicy, maxLength: 60),
          ],
        ),
      ],
    );
  }
}
