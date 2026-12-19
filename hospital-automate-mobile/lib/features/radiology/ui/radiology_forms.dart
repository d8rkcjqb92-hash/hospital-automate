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
import '../../doctor/data/doctor_models.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/imaging_repository.dart';

/// A radiology sheet's body: saves through [submit] and pops `true` once
/// the server has answered.
abstract class ImagingFormState<T extends StatefulWidget> extends State<T> {
  ValueNotifier<bool> get saving;
  String? error;

  /// Runs [write]; on success closes the sheet, otherwise shows why.
  Future<void> save(Future<void> Function() write) async {
    final t = context.l10n;
    setState(() => error = null);
    saving.value = true;
    try {
      await write();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (e) {
      if (mounted) setState(() => error = bookingErrorMessage(t, e));
    } finally {
      if (mounted) saving.value = false;
    }
  }

  Future<void> submit();

  Widget errorAlert() => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x3),
          child: HmsAlert(tone: AlertTone.danger, title: error!),
        );
}

typedef _FormBody = Widget Function(
  GlobalKey<ImagingFormState> key,
  ValueNotifier<bool>,
);

Future<bool> _openForm(
  BuildContext context, {
  required String title,
  String? description,
  required String saveLabel,
  required _FormBody body,
}) async {
  final t = context.l10n;
  final form = GlobalKey<ImagingFormState>();
  final saving = ValueNotifier(false);
  final done = await showHmsModal<bool>(
    context,
    title: title,
    description: description,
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
          key: const ValueKey('img-save'),
          label: saveLabel,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
  return done ?? false;
}

String studyLine(ImagingStudy s) =>
    [s.patientName, s.examination].where((v) => v.isNotEmpty).join(' · ');

Future<bool> showImagingOrderForm(BuildContext context) {
  final t = context.l10n;
  return _openForm(
    context,
    title: t.imgNew,
    saveLabel: t.imgPlaceOrder,
    body: (key, saving) => _OrderForm(key: key, saving: saving),
  );
}

class _OrderForm extends StatefulWidget {
  const _OrderForm({super.key, required this.saving});

  final ValueNotifier<bool> saving;

  @override
  State<_OrderForm> createState() => _OrderFormState();
}

class _OrderFormState extends ImagingFormState<_OrderForm> {
  @override
  ValueNotifier<bool> get saving => widget.saving;

  final _search = TextEditingController();
  final _bodyPart = TextEditingController();
  final _indication = TextEditingController();
  List<PatientSummary>? _matches;
  PatientSummary? _patient;
  List<Visit> _visits = const [];
  int? _visitId;
  String _modality = imagingModalities.first;
  String _priority = imagingPriorities.first;

  @override
  void dispose() {
    _search.dispose();
    _bodyPart.dispose();
    _indication.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final t = context.l10n;
    final query = _search.text.trim();
    if (query.length < 2) return;
    try {
      final rows = await AppScope.read(context).doctor.searchPatients(query);
      if (mounted) setState(() => _matches = rows);
    } on Object catch (e) {
      if (mounted) setState(() => error = bookingErrorMessage(t, e));
    }
  }

  Future<void> _choose(PatientSummary patient) async {
    setState(() {
      _patient = patient;
      _matches = null;
      _visitId = null;
      _visits = const [];
    });
    try {
      final visits = await AppScope.read(context).doctor
          .visits(patientId: patient.id);
      if (mounted) setState(() => _visits = visits);
    } on Object {
      // The visit is optional; without the list the order has none.
      if (mounted) setState(() => _visits = const []);
    }
  }

  @override
  Future<void> submit() async {
    final t = context.l10n;
    final patient = _patient;
    if (patient == null ||
        _bodyPart.text.trim().isEmpty ||
        _indication.text.trim().isEmpty) {
      setState(() => error = t.imgOrderMissing);
      return;
    }
    final repo = AppScope.read(context).imaging;
    await save(
      () => repo.order(
        ImagingOrderDraft(
          patientId: patient.id,
          visitId: _visitId,
          modality: _modality,
          priority: _priority,
          bodyPart: _bodyPart.text,
          indication: _indication.text,
        ),
      ),
    );
  }

  Widget _choice(
    String key,
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) => DropdownButtonFormField<String>(
    key: ValueKey(key),
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
    ],
    onChanged: (v) => setState(() => onChanged(v ?? value)),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    const gap = SizedBox(height: AppSpacing.x3);
    final patient = _patient;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        errorAlert(),
        Text('${t.imgPatient} *', style: AppTypography.cardTitle()),
        const SizedBox(height: AppSpacing.x2),
        if (patient != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  patient.name,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _patient = null),
                child: Text(t.imgChange),
              ),
            ],
          )
        else ...[
          HmsTextField(
            key: const ValueKey('img-patient-search'),
            label: t.imgPatientSearch,
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _find(),
          ),
          const SizedBox(height: AppSpacing.x2),
          Align(
            alignment: Alignment.centerLeft,
            child: HmsButton(
              key: const ValueKey('img-patient-find'),
              label: t.imgFind,
              icon: LucideIcons.search,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _find,
            ),
          ),
          for (final p in _matches ?? const <PatientSummary>[])
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(p.name),
              subtitle: Text(
                [
                  ?p.uhid,
                  if (p.age != null) t.ageYears('${p.age}'),
                  ?p.phone,
                ].join(' · '),
              ),
              onTap: () => _choose(p),
            ),
        ],
        if (patient != null && _visits.isNotEmpty) ...[
          gap,
          DropdownButtonFormField<int?>(
            key: const ValueKey('img-visit'),
            initialValue: _visitId,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.imgVisit),
            items: [
              DropdownMenuItem(value: null, child: Text(t.imgNoVisit)),
              for (final v in _visits)
                DropdownMenuItem(
                  value: v.id,
                  child: Text(
                    [
                      formatDay(t, v.visitDate),
                      statusLabel(t, v.status),
                    ].join(' · '),
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _visitId = id),
          ),
        ],
        gap,
        _choice(
          'img-modality',
          '${t.imgModality} *',
          _modality,
          imagingModalities,
          (v) => _modality = v,
        ),
        gap,
        _choice(
          'img-priority',
          t.imgPriority,
          _priority,
          imagingPriorities,
          (v) => _priority = v,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('img-body-part'),
          label: t.imgBodyPart,
          controller: _bodyPart,
          required: true,
          placeholder: t.imgBodyPartHint,
          maxLength: 120,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('img-indication'),
          label: t.imgQuestion,
          controller: _indication,
          required: true,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}

Future<bool> showScheduleForm(BuildContext context, ImagingStudy study) {
  final t = context.l10n;
  return _openForm(
    context,
    title: t.imgScheduleTitle,
    description: studyLine(study),
    saveLabel: t.imgSchedule,
    body: (key, saving) =>
        _ScheduleForm(key: key, study: study, saving: saving),
  );
}

class _ScheduleForm extends StatefulWidget {
  const _ScheduleForm({super.key, required this.study, required this.saving});

  final ImagingStudy study;
  final ValueNotifier<bool> saving;

  @override
  State<_ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends ImagingFormState<_ScheduleForm> {
  @override
  ValueNotifier<bool> get saving => widget.saving;

  /// The next whole hour, a sensible slot the technician can change.
  late DateTime _when = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }();

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _when = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _when.hour,
        _when.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _when = DateTime(
        _when.year,
        _when.month,
        _when.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  @override
  Future<void> submit() async {
    final repo = AppScope.read(context).imaging;
    await save(() => repo.schedule(widget.study.id, _when));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        errorAlert(),
        Text(t.imgDateTime, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        Text(
          formatDateTime(t, _when),
          style: AppTypography.body(weight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.x2),
        Wrap(
          spacing: AppSpacing.x2,
          children: [
            HmsButton(
              label: t.date,
              icon: LucideIcons.calendarDays,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _pickDay,
            ),
            HmsButton(
              label: t.timeLabel,
              icon: LucideIcons.clock,
              size: HmsButtonSize.small,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _pickTime,
            ),
          ],
        ),
      ],
    );
  }
}

Future<bool> showPerformForm(BuildContext context, ImagingStudy study) {
  final t = context.l10n;
  return _openForm(
    context,
    title: t.imgPerformTitle,
    description: studyLine(study),
    saveLabel: t.imgMarkPerformed,
    body: (key, saving) => _PerformForm(key: key, study: study, saving: saving),
  );
}

class _PerformForm extends StatefulWidget {
  const _PerformForm({super.key, required this.study, required this.saving});

  final ImagingStudy study;
  final ValueNotifier<bool> saving;

  @override
  State<_PerformForm> createState() => _PerformFormState();
}

class _PerformFormState extends ImagingFormState<_PerformForm> {
  @override
  ValueNotifier<bool> get saving => widget.saving;
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Future<void> submit() async {
    final repo = AppScope.read(context).imaging;
    await save(() => repo.perform(widget.study.id, _notes.text));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      errorAlert(),
      HmsTextField(
        key: const ValueKey('img-notes'),
        label: context.l10n.imgTechNotes,
        controller: _notes,
        textInputAction: TextInputAction.done,
      ),
    ],
  );
}

Future<bool> showReportForm(BuildContext context, ImagingStudy study) {
  final t = context.l10n;
  return _openForm(
    context,
    title: t.imgReportTitle,
    description: [studyLine(study), study.accession].join(' · '),
    saveLabel: t.imgSignReport,
    body: (key, saving) => _ReportForm(key: key, study: study, saving: saving),
  );
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({super.key, required this.study, required this.saving});

  final ImagingStudy study;
  final ValueNotifier<bool> saving;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ImagingFormState<_ReportForm> {
  @override
  ValueNotifier<bool> get saving => widget.saving;
  final _findings = TextEditingController();
  final _impression = TextEditingController();

  @override
  void dispose() {
    _findings.dispose();
    _impression.dispose();
    super.dispose();
  }

  @override
  Future<void> submit() async {
    final t = context.l10n;
    if (_findings.text.trim().isEmpty || _impression.text.trim().isEmpty) {
      setState(() => error = t.imgReportMissing);
      return;
    }
    final repo = AppScope.read(context).imaging;
    await save(
      () => repo.report(widget.study.id, _findings.text, _impression.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final s = widget.study;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        errorAlert(),
        HmsAlert(
          title: t.imgQuestion,
          message: [
            s.indication,
            if (s.technicianNotes.isNotEmpty)
              t.imgTechnicianSaid(s.technicianNotes),
          ].join(' · '),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('img-findings'),
          label: t.imgFindings,
          controller: _findings,
          required: true,
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('img-impression'),
          label: t.imgImpression,
          controller: _impression,
          required: true,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AppSpacing.x2),
        Text(t.imgReportLocks, style: AppTypography.small()),
      ],
    );
  }
}
