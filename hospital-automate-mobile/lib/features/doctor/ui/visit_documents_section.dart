import 'package:flutter/foundation.dart' show Uint8List;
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
import '../../doctors/data/directory_repository.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/document_pdf.dart';
import '../data/visit_documents.dart';
import 'consultation_sections.dart';

typedef _Documents = ({List<MedicalCertificate> certs, List<Referral> refs});

String certificateKindLabel(AppLocalizations t, String kind) => switch (kind) {
  'Sick leave' => t.docKindSickLeave,
  'Fitness' => t.docKindFitness,
  'Other' => t.docKindOther,
  _ => kind,
};

String urgencyLabel(AppLocalizations t, String urgency) => switch (urgency) {
  'Routine' => t.docUrgencyRoutine,
  'Urgent' => t.docUrgencyUrgent,
  'Emergency' => t.docUrgencyEmergency,
  _ => urgency,
};

String referralStatusLabel(AppLocalizations t, String status) =>
    switch (status) {
      'Pending' => t.docStatusPending,
      'Accepted' => t.docStatusAccepted,
      'Declined' => t.docStatusDeclined,
      'Completed' => t.docStatusCompleted,
      _ => status,
    };

/// Web consultation tab "Certificates & referrals" (VisitDocuments): the
/// patient's certificates and referrals, issued and signed by the doctor.
class VisitDocumentsSection extends StatefulWidget {
  const VisitDocumentsSection({super.key, required this.context});

  final ConsultationContext context;

  @override
  State<VisitDocumentsSection> createState() => _VisitDocumentsSectionState();
}

class _VisitDocumentsSectionState extends State<VisitDocumentsSection> {
  ConsultationContext get _c => widget.context;
  late final _repo = AppScope.read(context).visitDocuments;
  late final RecordLoader<_Documents> _loader = RecordLoader(() async {
    final patient = _c.visit.patientId!;
    final results = await Future.wait([
      _repo.certificates(patient),
      _repo.referrals(patient),
    ]);
    return (
      certs: results[0] as List<MedicalCertificate>,
      refs: results[1] as List<Referral>,
    );
  });
  final Set<int> _busy = {};
  String? _notice;
  String? _error;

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

  Future<void> _issue() async {
    final t = context.l10n;
    setState(() => _notice = _error = null);
    final saved = await _showCertificateForm(context, _c, _repo);
    if (saved == null || !mounted) return;
    setState(() => _notice = t.docIssued);
    await _loader.load();
  }

  Future<void> _refer() async {
    final t = context.l10n;
    setState(() => _notice = _error = null);
    final List<DirectoryDoctor> doctors;
    try {
      doctors = await AppScope.read(context).directory.doctors();
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
      return;
    }
    if (!mounted) return;
    final others = [
      for (final d in doctors)
        if (d.id != _c.visit.doctorId) d,
    ];
    final saved = await _showReferralForm(context, _c, _repo, others);
    if (saved == null || !mounted) return;
    setState(() => _notice = t.docSent);
    await _loader.load();
  }

  /// Builds the printable PDF and opens the phone's print dialog, which
  /// also saves or shares it (web PrintSheet "Print / Save PDF").
  Future<void> _print(String name, Future<Uint8List> Function() build) async {
    final t = context.l10n;
    final files = AppScope.read(context).deviceFiles;
    setState(() => _notice = _error = null);
    try {
      await files.showPdf(name, await build());
    } on Object catch (_) {
      if (mounted) setState(() => _error = t.docPrintFailed);
    }
  }

  Widget _printButton(String key, VoidCallback onPressed) => Align(
    alignment: Alignment.centerLeft,
    child: HmsButton(
      key: ValueKey(key),
      label: context.l10n.docPrint,
      icon: LucideIcons.printer,
      size: HmsButtonSize.small,
      variant: HmsButtonVariant.secondary,
      surface: HmsSurface.card,
      onPressed: onPressed,
    ),
  );

  Future<void> _setStatus(Referral r, String status) async {
    if (status == r.status || _busy.contains(r.id)) return;
    final t = context.l10n;
    setState(() {
      _busy.add(r.id);
      _notice = _error = null;
    });
    try {
      await _repo.setReferralStatus(r.id, status);
      if (mounted) {
        setState(
          () => _notice = t.docStatusMarked(
            referralStatusLabel(t, status).toLowerCase(),
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = bookingErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _busy.remove(r.id));
    }
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final patient = _c.visit.patientName ?? t.patientLabel;
    final canWrite = _c.doctor != null && _c.visit.patientId != null;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.docTitle, icon: LucideIcons.fileText),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.docListHint(patient), style: AppTypography.small()),
                if (_notice != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(tone: AlertTone.success, title: _notice!),
                ],
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(tone: AlertTone.danger, title: _error!),
                ],
                if (canWrite) ...[
                  const SizedBox(height: AppSpacing.x3),
                  Wrap(
                    spacing: AppSpacing.x2,
                    runSpacing: AppSpacing.x2,
                    children: [
                      HmsButton(
                        key: const ValueKey('doc-issue'),
                        label: t.docIssue,
                        icon: LucideIcons.fileText,
                        size: HmsButtonSize.small,
                        surface: HmsSurface.card,
                        onPressed: _issue,
                      ),
                      HmsButton(
                        key: const ValueKey('doc-refer'),
                        label: t.docReferTitle,
                        icon: LucideIcons.send,
                        size: HmsButtonSize.small,
                        variant: HmsButtonVariant.secondary,
                        surface: HmsSurface.card,
                        onPressed: _refer,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (_c.visit.patientId != null)
            RecordSection<_Documents>(
              loader: _loader,
              builder: (context, docs) => _list(t, docs),
            ),
        ],
      ),
    );
  }

  Widget _list(AppLocalizations t, _Documents docs) {
    if (docs.certs.isEmpty && docs.refs.isEmpty) {
      return HmsEmptyState(
        compact: true,
        title: t.docNoneYet,
        description: t.docNoneYetHint,
      );
    }
    return HmsDividedColumn(
      children: [
        for (final c in docs.certs)
          Padding(
            padding: AppSpacing.cardRow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.docCertificateRow(certificateKindLabel(t, c.kind)),
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  [
                    formatDateTime(t, c.issuedAt),
                    if (c.doctorName.isNotEmpty) c.doctorName,
                  ].join(' · '),
                  style: AppTypography.small(),
                ),
                const SizedBox(height: AppSpacing.x2),
                _printButton(
                  'cert-print-${c.id}',
                  () => _print('CERT-${c.id}', () => certificatePdf(c)),
                ),
              ],
            ),
          ),
        for (final r in docs.refs)
          Padding(
            padding: AppSpacing.cardRow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t.docReferralRow(r.to),
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  [
                    formatDateTime(t, r.createdAt),
                    if (r.urgency.isNotEmpty) urgencyLabel(t, r.urgency),
                    if (r.referringDoctorName.isNotEmpty) r.referringDoctorName,
                  ].join(' · '),
                  style: AppTypography.small(),
                ),
                const SizedBox(height: AppSpacing.x2),
                _printButton(
                  'ref-print-${r.id}',
                  () => _print('REF-${r.id}', () => referralPdf(r)),
                ),
                const SizedBox(height: AppSpacing.x2),
                DropdownButtonFormField<String>(
                  key: ValueKey('ref-status-${r.id}'),
                  initialValue: r.status,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: t.docStatusOf('${r.id}'),
                  ),
                  items: [
                    for (final s in {...referralStatuses, r.status})
                      DropdownMenuItem(
                        value: s,
                        child: Text(referralStatusLabel(t, s)),
                      ),
                  ],
                  onChanged: _busy.contains(r.id) || _c.doctor == null
                      ? null
                      : (s) => s == null ? null : _setStatus(r, s),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Modal footer: Cancel and a save button run through [submit].
List<Widget> _footer(
  BuildContext dialogContext,
  AppLocalizations t,
  ValueNotifier<bool> saving,
  String saveKey,
  String saveLabel,
  VoidCallback submit,
) => [
  HmsButton(
    label: t.cancel,
    variant: HmsButtonVariant.secondary,
    surface: HmsSurface.card,
    onPressed: () => Navigator.of(dialogContext).pop(),
  ),
  ValueListenableBuilder<bool>(
    valueListenable: saving,
    builder: (_, busy, _) => HmsButton(
      key: ValueKey(saveKey),
      label: saveLabel,
      surface: HmsSurface.card,
      onPressed: busy ? null : submit,
    ),
  ),
];

Future<MedicalCertificate?> _showCertificateForm(
  BuildContext context,
  ConsultationContext c,
  VisitDocumentsRepository repo,
) {
  final t = context.l10n;
  final form = GlobalKey<_CertificateFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<MedicalCertificate>(
    context,
    title: t.docCertTitle,
    description: t.docCertIntro(c.visit.patientName ?? t.patientLabel),
    body: _CertificateForm(key: form, c: c, repo: repo, saving: saving),
    actions: (dialogContext) => _footer(
      dialogContext,
      t,
      saving,
      'cert-save',
      t.docIssue,
      () => form.currentState?.submit(),
    ),
  ).whenComplete(saving.dispose);
}

class _CertificateForm extends StatefulWidget {
  const _CertificateForm({
    super.key,
    required this.c,
    required this.repo,
    required this.saving,
  });

  final ConsultationContext c;
  final VisitDocumentsRepository repo;
  final ValueNotifier<bool> saving;

  @override
  State<_CertificateForm> createState() => _CertificateFormState();
}

class _CertificateFormState extends State<_CertificateForm> {
  final _diagnosis = TextEditingController();
  final _remarks = TextEditingController();
  String _kind = sickLeave;
  late DateTime _start = DateUtils.dateOnly(DateTime.now());
  DateTime? _end;
  String? _error;

  @override
  void dispose() {
    _diagnosis.dispose();
    _remarks.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial, DateTime first) => showDatePicker(
    context: context,
    initialDate: initial.isBefore(first) ? first : initial,
    firstDate: first,
    lastDate: DateTime.now().add(const Duration(days: 366)),
  );

  Future<void> submit() async {
    final t = context.l10n;
    final end = _end;
    final problem = _kind == sickLeave && end == null
        ? t.docEndRequired
        : end != null && end.isBefore(_start)
        ? t.docEndBeforeStart
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await widget.repo.issueCertificate(
        CertificateDraft(
          patientId: widget.c.visit.patientId!,
          kind: _kind,
          startDate: _start,
          endDate: end,
          diagnosis: _diagnosis.text,
          remarks: _remarks.text,
        ),
      );
      if (mounted) Navigator.of(context).pop(saved);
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
    final yearAgo = DateTime.now().subtract(const Duration(days: 366));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        DropdownButtonFormField<String>(
          key: const ValueKey('cert-kind'),
          initialValue: _kind,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.docType} *'),
          items: [
            for (final k in certificateKinds)
              DropdownMenuItem(
                value: k,
                child: Text(certificateKindLabel(t, k)),
              ),
          ],
          onChanged: (k) => setState(() => _kind = k ?? _kind),
        ),
        gap,
        HmsTextField(
          key: const ValueKey('cert-diagnosis'),
          label: t.docDiagnosis,
          controller: _diagnosis,
          maxLength: 255,
        ),
        gap,
        HmsButton(
          key: const ValueKey('cert-start'),
          label: '${t.docFrom} *: ${formatDay(t, _start)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () async {
            final picked = await _pick(_start, yearAgo);
            if (picked != null && mounted) setState(() => _start = picked);
          },
        ),
        gap,
        HmsButton(
          key: const ValueKey('cert-end'),
          label:
              '${t.docTo}${_kind == sickLeave ? ' *' : ''}: '
              '${_end == null ? t.docNotSet : formatDay(t, _end)}',
          icon: LucideIcons.calendarDays,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () async {
            final picked = await _pick(_end ?? _start, _start);
            if (picked != null && mounted) setState(() => _end = picked);
          },
        ),
        gap,
        HmsTextField(
          key: const ValueKey('cert-remarks'),
          label: t.docRemarks,
          controller: _remarks,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}

Future<Referral?> _showReferralForm(
  BuildContext context,
  ConsultationContext c,
  VisitDocumentsRepository repo,
  List<DirectoryDoctor> doctors,
) {
  final t = context.l10n;
  final form = GlobalKey<_ReferralFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<Referral>(
    context,
    title: t.docReferTitle,
    description: t.docReferIntro,
    body: _ReferralForm(
      key: form,
      c: c,
      repo: repo,
      doctors: doctors,
      saving: saving,
    ),
    actions: (dialogContext) => _footer(
      dialogContext,
      t,
      saving,
      'ref-save',
      t.docSend,
      () => form.currentState?.submit(),
    ),
  ).whenComplete(saving.dispose);
}

class _ReferralForm extends StatefulWidget {
  const _ReferralForm({
    super.key,
    required this.c,
    required this.repo,
    required this.doctors,
    required this.saving,
  });

  final ConsultationContext c;
  final VisitDocumentsRepository repo;
  final List<DirectoryDoctor> doctors;
  final ValueNotifier<bool> saving;

  @override
  State<_ReferralForm> createState() => _ReferralFormState();
}

class _ReferralFormState extends State<_ReferralForm> {
  final _external = TextEditingController();
  final _specialty = TextEditingController();
  final _reason = TextEditingController();
  bool _internal = true;
  int? _doctorId;
  String _urgency = referralUrgencies.first;
  String? _error;

  @override
  void dispose() {
    _external.dispose();
    _specialty.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    final target = _internal
        ? _doctorId != null
        : _external.text.trim().isNotEmpty;
    if (!target || _reason.text.trim().isEmpty) {
      setState(() => _error = t.apptFillRequired);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await widget.repo.refer(
        ReferralDraft(
          patientId: widget.c.visit.patientId!,
          visitId: widget.c.visit.id,
          toDoctorId: _internal ? _doctorId : null,
          toExternal: _internal ? '' : _external.text,
          specialty: _specialty.text,
          urgency: _urgency,
          reason: _reason.text,
        ),
      );
      if (mounted) Navigator.of(context).pop(saved);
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
        DropdownButtonFormField<bool>(
          key: const ValueKey('ref-target'),
          initialValue: _internal,
          isExpanded: true,
          decoration: InputDecoration(labelText: '${t.docReferTo} *'),
          items: [
            DropdownMenuItem(value: true, child: Text(t.docInternal)),
            DropdownMenuItem(value: false, child: Text(t.docExternal)),
          ],
          onChanged: (v) => setState(() => _internal = v ?? _internal),
        ),
        gap,
        if (_internal)
          DropdownButtonFormField<int>(
            key: const ValueKey('ref-doctor'),
            initialValue: _doctorId,
            isExpanded: true,
            decoration: InputDecoration(labelText: '${t.doctor} *'),
            hint: Text(t.docChooseDoctor),
            items: [
              for (final d in widget.doctors)
                DropdownMenuItem(
                  value: d.id,
                  child: Text(
                    d.specialization.isEmpty
                        ? d.name
                        : '${d.name} (${d.specialization})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _doctorId = id),
          )
        else
          HmsTextField(
            key: const ValueKey('ref-external'),
            label: t.docFacility,
            controller: _external,
            required: true,
            maxLength: 200,
          ),
        gap,
        HmsTextField(
          key: const ValueKey('ref-specialty'),
          label: t.docSpecialty,
          controller: _specialty,
          maxLength: 100,
        ),
        gap,
        DropdownButtonFormField<String>(
          key: const ValueKey('ref-urgency'),
          initialValue: _urgency,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.docUrgency),
          items: [
            for (final u in referralUrgencies)
              DropdownMenuItem(value: u, child: Text(urgencyLabel(t, u))),
          ],
          onChanged: (u) => setState(() => _urgency = u ?? _urgency),
        ),
        gap,
        HmsTextField(
          key: const ValueKey('ref-reason'),
          label: t.docReason,
          controller: _reason,
          required: true,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
