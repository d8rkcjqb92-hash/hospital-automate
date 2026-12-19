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
import '../data/visit_documents.dart';
import 'consultation_sections.dart';
import 'doctor_ui.dart' show today;

enum DoseProblem { vaccineMissing, doseNumber, nextNotAfter }

/// Web VisitImmunizations `save` checks (the server checks the same).
DoseProblem? doseProblem(DoseDraft d) {
  if (d.vaccine.trim().isEmpty) return DoseProblem.vaccineMissing;
  if (d.doseNumber < 1) return DoseProblem.doseNumber;
  final next = d.nextDueOn;
  if (next != null && !next.isAfter(d.administeredOn)) {
    return DoseProblem.nextNotAfter;
  }
  return null;
}

String _problemText(AppLocalizations t, DoseProblem p) => switch (p) {
  DoseProblem.vaccineMissing => t.vacNameRequired,
  DoseProblem.doseNumber => t.vacDoseInvalid,
  DoseProblem.nextNotAfter => t.vacNextAfter,
};

String routeLabel(AppLocalizations t, String route) => switch (route) {
  'IM' => t.vacRouteIM,
  'SC' => t.vacRouteSC,
  'ID' => t.vacRouteID,
  'Oral' => t.vacRouteOral,
  'Nasal' => t.vacRouteNasal,
  _ => route,
};

/// Web consultation tab "Vaccinations" (VisitImmunizations): the patient's
/// register; doses are corrected (audited), never deleted.
class ImmunizationsSection extends StatefulWidget {
  const ImmunizationsSection({super.key, required this.context});

  final ConsultationContext context;

  @override
  State<ImmunizationsSection> createState() => _ImmunizationsSectionState();
}

class _ImmunizationsSectionState extends State<ImmunizationsSection> {
  ConsultationContext get _c => widget.context;
  late final _repo = AppScope.read(context).visitDocuments;
  late final RecordLoader<List<ImmunizationDose>> _loader = RecordLoader(
    () => _repo.immunizations(_c.visit.patientId!),
  );
  String? _notice;

  @override
  void initState() {
    super.initState();
    if (_c.visit.patientId != null) _loader.load();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  Future<void> _open({ImmunizationDose? editing}) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await _showDoseForm(context, _c, _repo, editing);
    if (saved == null || !mounted) return;
    setState(() => _notice = editing == null ? t.vacRecorded : t.vacCorrected);
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final canWrite = _c.doctor != null && _c.visit.patientId != null;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.vacTitle, icon: LucideIcons.syringe),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t.vacListHint(_c.visit.patientName ?? t.patientLabel),
                  style: AppTypography.small(),
                ),
                if (_notice != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(tone: AlertTone.success, title: _notice!),
                ],
                if (canWrite) ...[
                  const SizedBox(height: AppSpacing.x3),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: HmsButton(
                      key: const ValueKey('vac-record'),
                      label: t.vacRecordTitle,
                      icon: LucideIcons.syringe,
                      size: HmsButtonSize.small,
                      surface: HmsSurface.card,
                      onPressed: () => _open(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_c.visit.patientId != null)
            RecordSection<List<ImmunizationDose>>(
              loader: _loader,
              builder: (context, doses) => doses.isEmpty
                  ? HmsEmptyState(
                      compact: true,
                      icon: LucideIcons.syringe,
                      title: t.vacNone,
                    )
                  : HmsDividedColumn(
                      children: [for (final d in doses) _row(t, d, canWrite)],
                    ),
            ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, ImmunizationDose d, bool canWrite) {
    final due = d.dueStatus(today());
    final route = [
      if (d.route.isNotEmpty) routeLabel(t, d.route),
      if (d.site.isNotEmpty) d.site,
    ].join(' · ');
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
                  d.vaccine,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  [
                    t.vacDoseLine(
                      '${d.doseNumber}',
                      formatDay(t, d.administeredOn),
                    ),
                    if (route.isNotEmpty) route,
                    if (d.batchNumber.isNotEmpty) t.vacBatchLine(d.batchNumber),
                  ].join(' · '),
                  style: AppTypography.small(),
                ),
                if (due != null) ...[
                  const SizedBox(height: AppSpacing.x1),
                  Wrap(
                    spacing: AppSpacing.x2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        t.vacNextLine(formatDay(t, d.nextDueOn)),
                        style: AppTypography.small(),
                      ),
                      StatusBadge(
                        status: due == 'Overdue' ? 'Overdue' : 'Pending',
                        label: due == 'Overdue' ? t.vacOverdue : t.vacDue,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (canWrite)
            IconButton(
              key: ValueKey('dose-edit-${d.id}'),
              tooltip: t.vacCorrect,
              icon: const Icon(LucideIcons.pencil, size: 18),
              onPressed: () => _open(editing: d),
            ),
        ],
      ),
    );
  }
}

Future<ImmunizationDose?> _showDoseForm(
  BuildContext context,
  ConsultationContext c,
  VisitDocumentsRepository repo,
  ImmunizationDose? editing,
) {
  final t = context.l10n;
  final form = GlobalKey<_DoseFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<ImmunizationDose>(
    context,
    title: editing == null ? t.vacRecordTitle : t.vacCorrectTitle,
    description: editing == null
        ? t.vacFor(c.visit.patientName ?? t.patientLabel)
        : t.vacCorrectIntro,
    body: _DoseForm(
      key: form,
      c: c,
      repo: repo,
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
          key: const ValueKey('vac-save'),
          label: editing == null ? t.vacRecordDose : t.vacSaveCorrection,
          icon: LucideIcons.syringe,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _DoseForm extends StatefulWidget {
  const _DoseForm({
    super.key,
    required this.c,
    required this.repo,
    required this.editing,
    required this.saving,
  });

  final ConsultationContext c;
  final VisitDocumentsRepository repo;
  final ImmunizationDose? editing;
  final ValueNotifier<bool> saving;

  @override
  State<_DoseForm> createState() => _DoseFormState();
}

class _DoseFormState extends State<_DoseForm> {
  late final ImmunizationDose? _d = widget.editing;
  late final _vaccine = TextEditingController(text: _d?.vaccine ?? '');
  late final _dose = TextEditingController(text: '${_d?.doseNumber ?? 1}');
  late final _site = TextEditingController(text: _d?.site ?? '');
  late final _batch = TextEditingController(text: _d?.batchNumber ?? '');
  late final _maker = TextEditingController(text: _d?.manufacturer ?? '');
  late final _notes = TextEditingController(text: _d?.notes ?? '');
  late String _route = _d?.route ?? '';
  late DateTime _given = _d?.administeredOn ?? today();
  late DateTime? _next = _d?.nextDueOn;
  String? _error;

  @override
  void dispose() {
    for (final c in [_vaccine, _dose, _site, _batch, _maker, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  DoseDraft get _draft => DoseDraft(
    vaccine: _vaccine.text,
    doseNumber: int.tryParse(_dose.text.trim()) ?? 0,
    administeredOn: _given,
    batchNumber: _batch.text,
    manufacturer: _maker.text,
    route: _route,
    site: _site.text,
    nextDueOn: _next,
    notes: _notes.text,
  );

  Future<void> submit() async {
    final t = context.l10n;
    final draft = _draft;
    final problem = doseProblem(draft);
    if (problem != null) {
      setState(() => _error = _problemText(t, problem));
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final d = _d;
      final saved = d == null
          ? await widget.repo.recordDose(widget.c.visit.patientId!, draft)
          : await widget.repo.correctDose(d.id, draft);
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Future<void> _pickGiven() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _given.isAfter(now) ? now : _given,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _given = picked);
  }

  Future<void> _pickNext() async {
    final first = _given.add(const Duration(days: 1));
    final current = _next;
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null || current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: DateTime(first.year + 20),
    );
    if (picked != null && mounted) setState(() => _next = picked);
  }

  Widget _text(
    String key,
    String label,
    TextEditingController controller, {
    bool required = false,
    String? placeholder,
    int? maxLength,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: HmsTextField(
      key: ValueKey(key),
      label: label,
      controller: controller,
      required: required,
      placeholder: placeholder,
      maxLength: maxLength,
      keyboardType: keyboard,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final next = _next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        _text(
          'vac-vaccine',
          t.vacVaccine,
          _vaccine,
          required: true,
          placeholder: t.vacVaccineHint,
          maxLength: 150,
        ),
        _text(
          'vac-dose',
          t.vacDoseNo,
          _dose,
          required: true,
          keyboard: TextInputType.number,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x3),
          child: HmsButton(
            key: const ValueKey('vac-given'),
            label: '${t.vacGivenOn} *: ${formatDay(t, _given)}',
            icon: LucideIcons.calendarDays,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: _pickGiven,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x3),
          child: DropdownButtonFormField<String>(
            key: const ValueKey('vac-route'),
            initialValue: _route,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.vacRoute),
            items: [
              const DropdownMenuItem(value: '', child: Text('—')),
              for (final r in {...vaccineRoutes, if (_route.isNotEmpty) _route})
                DropdownMenuItem(value: r, child: Text(routeLabel(t, r))),
            ],
            onChanged: (r) => setState(() => _route = r ?? ''),
          ),
        ),
        _text(
          'vac-site',
          t.vacSite,
          _site,
          placeholder: t.vacSiteHint,
          maxLength: 60,
        ),
        _text('vac-batch', t.vacBatch, _batch, maxLength: 60),
        _text('vac-maker', t.vacManufacturer, _maker, maxLength: 120),
        Row(
          children: [
            Expanded(
              child: HmsButton(
                key: const ValueKey('vac-next'),
                label:
                    '${t.vacNextDue}: '
                    '${next == null ? t.docNotSet : formatDay(t, next)}',
                icon: LucideIcons.calendarDays,
                variant: HmsButtonVariant.secondary,
                surface: HmsSurface.card,
                onPressed: _pickNext,
              ),
            ),
            if (next != null)
              TextButton(
                onPressed: () => setState(() => _next = null),
                child: Text(t.vacClear),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        _text('vac-notes', t.vacNotes, _notes),
      ],
    );
  }
}
