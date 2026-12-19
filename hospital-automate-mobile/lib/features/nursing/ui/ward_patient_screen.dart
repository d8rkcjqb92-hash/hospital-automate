import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/tone.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../doctor/data/doctor_models.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../data/nursing_models.dart';
import '../data/nursing_repository.dart';
import 'nursing_ui.dart';
import 'ward_assessment_section.dart';
import 'ward_care_sections.dart';
import 'ward_medication_section.dart';
import 'ward_vitals_section.dart';

/// What every section of a ward record needs: the patient, where they are
/// cared for, and the repository. Built once per page load.
@immutable
class WardContext {
  const WardContext({
    required this.repository,
    required this.hospitalId,
    required this.patient,
    required this.admissions,
    required this.openVisits,
  });

  final NursingRepository repository;
  final int hospitalId;
  final PatientSummary patient;

  /// Stays still in the ward (Admitted or Discharge Initiated).
  final List<Admission> admissions;
  final List<Visit> openVisits;

  /// The stay a note or dose belongs to, when the patient is admitted.
  Admission? get currentAdmission =>
      admissions.isEmpty ? null : admissions.first;

  /// "Name · UHID" for confirmations, so the right patient is checked.
  String identity(AppLocalizations t) => [
    patient.name,
    if (patient.uhid != null) '${t.patientId}: ${patient.uhid}',
  ].join(' · ');
}

/// `/nurses/patients/:id`: one patient of the nurse's duty. The server
/// answers 404 for a patient outside the nurse's care at this hospital.
class WardPatientScreen extends StatefulWidget {
  const WardPatientScreen({super.key, required this.patientId});

  final int patientId;

  @override
  State<WardPatientScreen> createState() => _WardPatientScreenState();
}

class _WardPatientScreenState extends State<WardPatientScreen> {
  late final RecordLoader<WardContext> _loader = RecordLoader(_fetch);
  bool _discharging = false;
  String? _notice;
  String? _error;

  /// Web Nurses "Start Discharge": asks first; the IPD module then takes the
  /// stay through readiness and completion.
  Future<void> _startDischarge(WardContext ward, Admission stay) async {
    final t = context.l10n;
    final ok = await showHmsConfirm(
      context,
      title: t.wardStartDischarge,
      message: t.wardStartDischargeAsk(ward.patient.name),
      confirmLabel: t.wardStartDischarge,
    );
    if (!ok || !mounted) return;
    final ipd = AppScope.read(context).ipd;
    setState(() {
      _discharging = true;
      _notice = _error = null;
    });
    try {
      await ipd.initiateDischarge(stay.id);
      if (mounted) setState(() => _notice = t.wardDischargeStarted);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () =>
              _error = t.wardDischargeNotStarted(bookingErrorMessage(t, error)),
        );
      }
    } finally {
      if (mounted) setState(() => _discharging = false);
    }
    await _loader.load();
  }

  Future<WardContext> _fetch() async {
    final services = AppScope.read(context);
    final repo = services.nursing;
    final hospitalId = services.session.state.activeHospitalId ?? 0;
    final results = await Future.wait<Object>([
      repo.patient(widget.patientId),
      repo.admissions(patientId: widget.patientId),
      repo.openVisits(widget.patientId),
    ]);
    return WardContext(
      repository: repo,
      hospitalId: hospitalId,
      patient: results[0] as PatientSummary,
      admissions: [
        for (final a in results[1] as List<Admission>)
          if (a.inWard && a.patientId == widget.patientId) a,
      ],
      openVisits: results[2] as List<Visit>,
    );
  }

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            label: t.wardPatients,
            icon: LucideIcons.arrowLeft,
            variant: HmsButtonVariant.ghost,
            size: HmsButtonSize.small,
            onPressed: () => context.go(NursingRoutes.ward),
          ),
        ),
        const SizedBox(height: AppSpacing.x2),
        RecordSection<WardContext>(
          loader: _loader,
          builder: (context, ward) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                title: ward.patient.name,
                description: [
                  if (ward.patient.uhid != null)
                    '${t.patientId}: ${ward.patient.uhid}',
                  if (ward.patient.age != null)
                    t.ageYears('${ward.patient.age}'),
                  ?ward.patient.gender,
                ].join(' · '),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (_notice != null) ...[
                HmsAlert(tone: AlertTone.success, title: _notice!),
                const SizedBox(height: AppSpacing.x4),
              ],
              if (_error != null) ...[
                HmsAlert(tone: AlertTone.danger, title: _error!),
                const SizedBox(height: AppSpacing.x4),
              ],
              _StayCard(
                ward: ward,
                onStartDischarge: _discharging
                    ? null
                    : (stay) => _startDischarge(ward, stay),
              ),
              const SizedBox(height: AppSpacing.x4),
              WardVitalsSection(
                key: ValueKey('vitals-${ward.patient.id}'),
                ward: ward,
              ),
              const SizedBox(height: AppSpacing.x4),
              WardMedicationSection(
                key: ValueKey('mar-${ward.patient.id}'),
                ward: ward,
              ),
              const SizedBox(height: AppSpacing.x4),
              WardNotesSection(
                key: ValueKey('notes-${ward.patient.id}'),
                ward: ward,
              ),
              const SizedBox(height: AppSpacing.x4),
              WardTasksSection(
                key: ValueKey('tasks-${ward.patient.id}'),
                ward: ward,
              ),
              // Web parity: the Nurses page's "Patient Assessment" tab.
              const SizedBox(height: AppSpacing.x4),
              WardAssessmentSection(
                key: ValueKey('assess-${ward.patient.id}'),
                ward: ward,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the patient is cared for: their stay, or open OPD visits.
class _StayCard extends StatelessWidget {
  const _StayCard({required this.ward, this.onStartDischarge});

  final WardContext ward;

  /// Starts the discharge of an Admitted stay; null while one is starting.
  final void Function(Admission stay)? onStartDischarge;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final stay = ward.currentAdmission;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.admissionAndVisits,
            icon: LucideIcons.bedDouble,
          ),
          if (stay == null && ward.openVisits.isEmpty)
            HmsEmptyState(compact: true, title: t.noActiveStay)
          else
            HmsDividedColumn(
              children: [
                if (stay != null) ...[
                  DetailRow(
                    label: t.status,
                    value: wardStatusLabel(t, stay.status),
                  ),
                  DetailRow(
                    label: t.wardAndBed,
                    value: stay.awaitingBed
                        ? t.awaitingBed
                        : [
                            ?stay.wardName,
                            if (stay.roomNumber != null)
                              t.roomNumber(stay.roomNumber!),
                            if (stay.bedNumber != null)
                              t.bedNumber(stay.bedNumber!),
                          ].join(' · '),
                  ),
                  DetailRow(
                    label: t.admittedOn,
                    value: formatDateTime(t, stay.admittedAt),
                  ),
                  DetailRow(label: t.admittingDoctor, value: stay.doctorName),
                  DetailRow(label: t.admissionReason, value: stay.reason),
                  if (stay.status == 'Admitted')
                    Padding(
                      padding: AppSpacing.cardRow,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: HmsButton(
                          key: const ValueKey('start-discharge'),
                          label: t.wardStartDischarge,
                          icon: LucideIcons.logOut,
                          size: HmsButtonSize.small,
                          variant: HmsButtonVariant.secondary,
                          surface: HmsSurface.card,
                          onPressed: onStartDischarge == null
                              ? null
                              : () => onStartDischarge!(stay),
                        ),
                      ),
                    ),
                ],
                for (final visit in ward.openVisits)
                  DetailRow(
                    label: t.opdVisitOn(formatDay(t, visit.visitDate)),
                    value: [
                      ?visit.doctorName,
                      statusLabel(t, visit.status),
                      ?visit.chiefComplaint,
                    ].join(' · '),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
