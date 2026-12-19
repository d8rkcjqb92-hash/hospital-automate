import 'package:material_ui/material_ui.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/directory_repository.dart';
import 'doctors_directory_screen.dart' show doctorStatusLabel;

/// Web Doctors "Add doctor" / "Edit {name}". Returns what was saved.
Future<DirectoryDoctor?> showDoctorForm(
  BuildContext context, {
  DirectoryDoctor? editing,
}) {
  final t = context.l10n;
  final hospital = AppScope.read(context).session.state.activeHospital?.name;
  final form = GlobalKey<_DoctorFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<DirectoryDoctor>(
    context,
    title: editing == null ? t.drAdd : t.drEditTitle(editing.name),
    description: hospital == null ? null : t.drAt(hospital),
    body: _DoctorForm(key: form, editing: editing, saving: saving),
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
          key: const ValueKey('df-save'),
          label: editing == null ? t.drAdd : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _DoctorForm extends StatefulWidget {
  const _DoctorForm({super.key, required this.editing, required this.saving});

  final DirectoryDoctor? editing;
  final ValueNotifier<bool> saving;

  @override
  State<_DoctorForm> createState() => _DoctorFormState();
}

class _DoctorFormState extends State<_DoctorForm> {
  late final DirectoryDoctor? _d = widget.editing;
  late final _name = TextEditingController(text: _d?.name ?? '');
  late final _speciality = TextEditingController(
    text: _d?.specialization ?? '',
  );
  late final _registration = TextEditingController(
    text: _d?.registrationNumber ?? '',
  );
  late final _phone = TextEditingController(text: _d?.phone ?? '');
  late final _email = TextEditingController(text: _d?.email ?? '');
  late final _experience = TextEditingController(text: _d?.experience ?? '');
  late final _hours = TextEditingController(text: _d?.availability ?? '');
  late String _status = _d?.status ?? DoctorStatus.available;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _name,
      _speciality,
      _registration,
      _phone,
      _email,
      _experience,
      _hours,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final required = [_name, _speciality, _phone, _experience, _hours];
    if (required.any((c) => c.text.trim().isEmpty)) {
      setState(() => _error = t.apptFillRequired);
      return;
    }
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return;
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await services.directory.saveDoctor(
        DoctorDraft(
          name: _name.text,
          specialization: _speciality.text,
          registrationNumber: _registration.text,
          phone: _phone.text,
          email: _email.text,
          experience: _experience.text,
          availability: _hours.text,
          status: _status,
        ),
        hospitalId,
        id: _d?.id,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    bool required = false,
    String? hint,
    String? placeholder,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: HmsTextField(
      key: ValueKey(key),
      label: label,
      controller: controller,
      required: required,
      hint: hint,
      placeholder: placeholder,
      keyboardType: keyboard,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final statuses = [
      ...DoctorStatus.all,
      if (!DoctorStatus.all.contains(_status)) _status,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(
            tone: AlertTone.danger,
            title: t.apptNotSaved,
            message: _error,
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        _field(
          'df-name',
          t.fullName,
          _name,
          required: true,
          placeholder: t.drNameHint,
        ),
        _field(
          'df-specialization',
          t.drSpeciality,
          _speciality,
          required: true,
        ),
        _field(
          'df-registration',
          t.drRegistration,
          _registration,
          hint: t.drRegistrationHint,
        ),
        _field(
          'df-phone',
          t.ptPhone,
          _phone,
          required: true,
          keyboard: TextInputType.phone,
        ),
        _field(
          'df-email',
          t.drLoginEmail,
          _email,
          hint: (_d?.loginLinked ?? false) ? t.drLoginLinked : t.drLoginHint,
          keyboard: TextInputType.emailAddress,
        ),
        _field(
          'df-experience',
          t.drExperience,
          _experience,
          required: true,
          hint: t.drExperienceHint,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x3),
          child: DropdownButtonFormField<String>(
            key: const ValueKey('df-status'),
            initialValue: _status,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.status),
            items: [
              for (final s in statuses)
                DropdownMenuItem(
                  value: s,
                  child: Text(doctorStatusLabel(t, s)),
                ),
            ],
            onChanged: (s) => setState(() => _status = s ?? _status),
          ),
        ),
        _field(
          'df-availability',
          t.drOpdHours,
          _hours,
          required: true,
          hint: t.drOpdHoursHint,
        ),
      ],
    );
  }
}
