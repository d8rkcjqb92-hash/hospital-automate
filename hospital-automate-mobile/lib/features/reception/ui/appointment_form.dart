import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/data/doctor_models.dart';
import '../../emergency/data/emergency_models.dart' show DoctorOption;
import '../../patient/data/appointment_models.dart';
import '../../patient/ui/patient_ui.dart' show formatDay;
import '../data/reception_repository.dart';

/// Most patient suggestions shown under the name (web: 8).
const _maxSuggestions = 8;
final _clock = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// Web Appointments `resolvePatientId`: the patient with this exact name
/// (case and spaces aside), preferring one whose phone ends in [contact].
PatientSummary? matchBookingPatient(
  List<PatientSummary> results,
  String name,
  String contact,
) {
  final wanted = name.trim().toLowerCase();
  final sameName = [
    for (final p in results)
      if (p.name.trim().toLowerCase() == wanted) p,
  ];
  final digits = contact.trim();
  for (final p in sameName) {
    if (digits.isNotEmpty && (p.phone ?? '').endsWith(digits)) return p;
  }
  return sameName.firstOrNull;
}

/// The server's reason when it gives one (a slot already taken names the
/// booking), otherwise the usual message for the kind of failure.
String bookingErrorMessage(AppLocalizations t, Object error) {
  if (error is! ApiException) return t.errorUnknown;
  final server = error.serverMessage;
  if (server != null) return server;
  final fields = error.fieldErrors.values.expand((v) => v).toList();
  if (fields.isNotEmpty) return fields.join(' ');
  return apiErrorMessage(t, error);
}

/// Books ([editing] null) or changes a booking (web Appointments form).
/// [doctors] null means they could not be loaded. Returns what was saved.
Future<Appointment?> showAppointmentForm(
  BuildContext context, {
  required List<DoctorOption>? doctors,
  required DateTime day,
  required DateTime today,
  Appointment? editing,
}) {
  final t = context.l10n;
  final form = GlobalKey<_AppointmentFormState>();
  final saving = ValueNotifier(false);
  final canBook = doctors?.isNotEmpty ?? false;
  return showHmsModal<Appointment>(
    context,
    title: editing == null ? t.apptNew : t.apptEditTitle(editing.ref),
    description: t.apptPatientHint,
    body: _AppointmentForm(
      key: form,
      doctors: doctors,
      day: day,
      today: today,
      editing: editing,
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
          key: const ValueKey('appt-save'),
          label: editing == null ? t.apptBook : t.apptSaveChanges,
          surface: HmsSurface.card,
          onPressed: busy || !canBook
              ? null
              : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _AppointmentForm extends StatefulWidget {
  const _AppointmentForm({
    super.key,
    required this.doctors,
    required this.day,
    required this.today,
    required this.editing,
    required this.saving,
  });

  final List<DoctorOption>? doctors;
  final DateTime day;
  final DateTime today;
  final Appointment? editing;
  final ValueNotifier<bool> saving;

  @override
  State<_AppointmentForm> createState() => _AppointmentFormState();
}

class _AppointmentFormState extends State<_AppointmentForm> {
  late final Appointment? _a = widget.editing;
  late final _name = TextEditingController(text: _a?.patientName ?? '');
  late final _contact = TextEditingController(text: _a?.contact ?? '');
  late final _village = TextEditingController(text: _a?.village ?? '');
  late final _time = TextEditingController(text: _a?.time ?? '');
  late final _reason = TextEditingController(text: _a?.reason ?? '');
  late DateTime _date = _a?.date ?? widget.day;
  late int? _doctorId = _a?.doctorId;
  List<PatientSummary> _suggestions = const [];
  int _searchRun = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(_suggest);
  }

  @override
  void dispose() {
    for (final c in [_name, _contact, _village, _time, _reason]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Existing patients for the typed name (from two letters; the newest
  /// answer wins when the desk types fast).
  Future<void> _suggest() async {
    final term = _name.text.trim();
    final run = ++_searchRun;
    if (term.length < 2) {
      if (_suggestions.isNotEmpty) setState(() => _suggestions = const []);
      return;
    }
    try {
      final rows = await AppScope.read(context).doctor.searchPatients(term);
      if (!mounted || run != _searchRun) return;
      setState(() => _suggestions = rows.take(_maxSuggestions).toList());
    } on Object {
      // Suggestions only help typing; saving still searches and reports.
      if (mounted && run == _searchRun) {
        setState(() => _suggestions = const []);
      }
    }
  }

  void _pick(PatientSummary patient) {
    _name.removeListener(_suggest);
    _name.text = patient.name;
    _name.addListener(_suggest);
    final phone = (patient.phone ?? '').replaceAll(RegExp(r'\D'), '');
    if (phone.isNotEmpty) {
      _contact.text = phone.length > 10
          ? phone.substring(phone.length - 10)
          : phone;
    }
    setState(() => _suggestions = const []);
  }

  String? _problem(AppLocalizations t) {
    final missing = [
      _name.text,
      _village.text,
      _time.text,
      _reason.text,
    ].any((v) => v.trim().isEmpty);
    if (missing || _doctorId == null) return t.apptFillRequired;
    if (!RegExp(r'^\d{10}$').hasMatch(_contact.text.trim())) {
      return t.apptContactInvalid;
    }
    if (!_clock.hasMatch(_time.text.trim())) return t.apptTimeInvalid;
    if (_a == null && _date.isBefore(widget.today)) return t.apptPastDate;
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
      final name = _name.text.trim();
      final contact = _contact.text.trim();
      final found = matchBookingPatient(
        await services.doctor.searchPatients(name),
        name,
        contact,
      );
      final patient =
          found ??
          await services.reception.createBookingPatient(
            name,
            contact,
            hospitalId,
          );
      final saved = await services.reception.saveAppointment(
        AppointmentDraft(
          patientId: patient.id,
          doctorId: _doctorId!,
          date: _date,
          time: _time.text.trim(),
          reason: _reason.text,
          village: _village.text,
          contact: contact,
        ),
        hospitalId,
        id: _a?.id,
        status: _a?.status,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickDate() async {
    final first = _a == null
        ? widget.today
        : widget.today.subtract(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) ? first : _date,
      firstDate: first,
      lastDate: widget.today.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final parts = _time.text.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 10,
        minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
      ),
    );
    if (picked == null) return;
    String two(int v) => '$v'.padLeft(2, '0');
    _time.text = '${two(picked.hour)}:${two(picked.minute)}';
  }

  /// The hospital's doctors, plus the booked one when it is not listed any
  /// more (web: names already on an appointment stay choosable).
  List<DoctorOption> _doctorChoices() {
    final list = [...?widget.doctors];
    final booked = _a?.doctorId;
    if (booked != null && list.every((d) => d.id != booked)) {
      list.add(DoctorOption(id: booked, name: _a?.doctorName ?? '#$booked'));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    const gap = SizedBox(height: AppSpacing.x3);
    final doctors = widget.doctors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(
            tone: AlertTone.danger,
            title: t.apptNotSaved,
            message: _error,
          ),
          gap,
        ],
        if (doctors == null) ...[
          HmsAlert(tone: AlertTone.danger, title: t.apptDoctorsFailed),
          gap,
        ] else if (doctors.isEmpty) ...[
          HmsAlert(
            tone: AlertTone.warning,
            title: t.apptNoDoctors,
            message: t.apptNoDoctorsHint,
          ),
          gap,
        ],
        Text(t.patientLabel, style: AppTypography.cardTitle()),
        gap,
        HmsTextField(
          key: const ValueKey('appt-patient'),
          label: t.apptPatientName,
          controller: _name,
          required: true,
        ),
        for (final p in _suggestions)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(LucideIcons.user, size: 18),
            title: Text(p.name),
            subtitle: p.phone == null ? null : Text(p.phone!),
            onTap: () => _pick(p),
          ),
        gap,
        HmsTextField(
          key: const ValueKey('appt-contact'),
          label: t.mobileNumber,
          controller: _contact,
          required: true,
          hint: t.apptTenDigits,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap,
        HmsTextField(
          key: const ValueKey('appt-village'),
          label: t.apptVillage,
          controller: _village,
          required: true,
        ),
        const SizedBox(height: AppSpacing.x5),
        Text(t.apptVisitSection, style: AppTypography.cardTitle()),
        gap,
        DropdownButtonFormField<int>(
          key: const ValueKey('appt-doctor'),
          initialValue: _doctorId,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.doctor} *'),
          hint: Text(t.selectDoctor),
          items: [
            for (final d in _doctorChoices())
              DropdownMenuItem(
                value: d.id,
                child: Text(d.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (id) => setState(() => _doctorId = id),
        ),
        gap,
        HmsButton(
          key: const ValueKey('appt-date'),
          label: '${t.date}: ${formatDay(t, _date)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: _pickDate,
        ),
        gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: HmsTextField(
                key: const ValueKey('appt-time'),
                label: t.timeLabel,
                controller: _time,
                required: true,
                hint: t.apptTimeHint,
                keyboardType: TextInputType.datetime,
                maxLength: 5,
              ),
            ),
            IconButton(
              tooltip: t.apptPickTime,
              icon: const Icon(LucideIcons.clock),
              onPressed: _pickTime,
            ),
          ],
        ),
        gap,
        HmsTextField(
          key: const ValueKey('appt-reason'),
          label: t.reasonForVisit,
          controller: _reason,
          required: true,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
