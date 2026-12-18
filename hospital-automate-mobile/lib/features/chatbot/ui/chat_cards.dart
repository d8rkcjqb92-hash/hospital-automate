import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/security/session_controller.dart';
import '../../patient/data/appointment_models.dart';
import '../../patient/ui/patient_routes.dart';
import '../../patient/ui/patient_ui.dart' show formatDay, statusLabel;
import '../data/chat_models.dart';
import 'chat_style.dart';

/// The card under a reply. The reply's intent (decided by the server) picks
/// it; its data comes from the same endpoints as the app's pages, so the
/// server's permission and release rules apply here too.
class ChatReplyCard extends StatelessWidget {
  const ChatReplyCard({
    super.key,
    required this.intent,
    required this.metrics,
    required this.onOpenPage,
  });

  final String intent;
  final ChatMetrics metrics;

  /// Closes the chat and opens a page of the app.
  final ValueChanged<String> onOpenPage;

  static const _support = {
    'EMERGENCY',
    'SELF_HARM',
    'MEDICAL_ADVICE',
    'HOSPITAL_LOCATION',
  };
  static const _appointments = {
    'CHECK_APPOINTMENT',
    'CANCEL_APPOINTMENT',
    'RESCHEDULE_APPOINTMENT',
  };

  @override
  Widget build(BuildContext context) {
    if (_support.contains(intent)) return SupportCard(metrics: metrics);
    final session = AppScope.of(context).session.state;
    if (session.isPatient) {
      if (_appointments.contains(intent)) {
        return _AppointmentsCard(metrics: metrics, onOpenPage: onOpenPage);
      }
      if (intent == 'PATIENT_PROFILE') return _PatientCard(metrics: metrics);
    }
    final link = session.isPatient
        ? _patientLink(context.l10n)
        : _staffLink(context.l10n, session);
    return link == null
        ? const SizedBox.shrink()
        : _LinkCard(link: link, metrics: metrics, onOpenPage: onOpenPage);
  }

  _PageLink? _patientLink(AppLocalizations t) => switch (intent) {
    'BOOK_APPOINTMENT' ||
    'FIND_DOCTOR' ||
    'DOCTOR_AVAILABILITY' => _bookLink(t),
    'BILLING_STATUS' => (
      path: PatientRoutes.bills,
      label: t.patientNavBills,
      icon: LucideIcons.receiptIndianRupee,
    ),
    'PRESCRIPTION_HISTORY' => (
      path: PatientRoutes.prescriptions,
      label: t.patientNavPrescriptions,
      icon: LucideIcons.pill,
    ),
    'LAB_RESULTS' => (
      path: PatientRoutes.labResults,
      label: t.patientNavLab,
      icon: LucideIcons.flaskConical,
    ),
    _ => null,
  };

  /// Only pages the person's role may open.
  _PageLink? _staffLink(AppLocalizations t, SessionState session) {
    final (module, link) = switch (intent) {
      'BOOK_APPOINTMENT' ||
      'CHECK_APPOINTMENT' ||
      'CANCEL_APPOINTMENT' ||
      'RESCHEDULE_APPOINTMENT' => (
        'Appointments',
        (
          path: '/appointments',
          label: t.navAppointments,
          icon: LucideIcons.calendarDays,
        ),
      ),
      'FIND_DOCTOR' || 'DOCTOR_AVAILABILITY' => (
        'Doctors',
        (path: '/doctors', label: t.navDoctors, icon: LucideIcons.stethoscope),
      ),
      'PATIENT_PROFILE' => (
        'Patients',
        (path: '/patients', label: t.navPatients, icon: LucideIcons.usersRound),
      ),
      'BILLING_STATUS' => (
        'Billing',
        (
          path: '/billing',
          label: t.navBilling,
          icon: LucideIcons.receiptIndianRupee,
        ),
      ),
      'PRESCRIPTION_HISTORY' => (
        'Prescriptions',
        (
          path: '/prescription',
          label: t.navPrescription,
          icon: LucideIcons.pill,
        ),
      ),
      'LAB_RESULTS' => (
        'Laboratory',
        (
          path: '/laboratory',
          label: t.navLaboratory,
          icon: LucideIcons.flaskConical,
        ),
      ),
      'MEDICINE_STOCK' => (
        'Pharmacy',
        (path: '/pharmacy', label: t.navPharmacy, icon: LucideIcons.pill),
      ),
      _ => (null, null),
    };
    return module != null && session.canView(module) ? link : null;
  }
}

typedef _PageLink = ({String path, String label, IconData icon});

_PageLink _bookLink(AppLocalizations t) => (
  path: PatientRoutes.book,
  label: t.bookAppointment,
  icon: LucideIcons.calendarPlus,
);

class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: ChatColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: ChatColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.link,
    required this.metrics,
    required this.onOpenPage,
  });

  final _PageLink link;
  final ChatMetrics metrics;
  final ValueChanged<String> onOpenPage;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onOpenPage(link.path),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(link.icon, size: 18, color: ChatColors.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                link.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: metrics.text,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: ChatColors.muted,
            ),
          ],
        ),
      ),
    ),
  );
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.link,
    required this.metrics,
    required this.onOpenPage,
  });

  final _PageLink link;
  final ChatMetrics metrics;
  final ValueChanged<String> onOpenPage;

  @override
  Widget build(BuildContext context) => _CardFrame(
    child: _LinkRow(link: link, metrics: metrics, onOpenPage: onOpenPage),
  );
}

/// The patient's next appointments. Changing one is done on the
/// appointments page, which says how (the hospital's reception).
class _AppointmentsCard extends StatefulWidget {
  const _AppointmentsCard({required this.metrics, required this.onOpenPage});

  final ChatMetrics metrics;
  final ValueChanged<String> onOpenPage;

  @override
  State<_AppointmentsCard> createState() => _AppointmentsCardState();
}

class _AppointmentsCardState extends State<_AppointmentsCard> {
  static const _limit = 3;
  late final Future<List<Appointment>> _upcoming = _load();

  Future<List<Appointment>> _load() async {
    final rows = await AppScope.read(context).patient.appointments();
    final upcoming = [
      for (final row in rows)
        if (row.isUpcoming) row,
    ]..sort((a, b) => a.sortKey.compareTo(b.sortKey));
    return upcoming.take(_limit).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final metrics = widget.metrics;
    return _CardFrame(
      child: FutureBuilder(
        future: _upcoming,
        // While loading, or if it fails, the links below still work; the
        // reply above already says it in words.
        builder: (context, snapshot) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in snapshot.data ?? const <Appointment>[]) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.doctorName ?? t.doctor,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: metrics.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        formatDay(t, row.date),
                        ?row.time,
                        statusLabel(t, row.status),
                      ].join(' · '),
                      style: TextStyle(
                        color: ChatColors.soft,
                        fontSize: metrics.small + 1,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: ChatColors.line),
            ],
            _LinkRow(
              link: (
                path: PatientRoutes.appointments,
                label: t.patientNavAppointments,
                icon: LucideIcons.calendarDays,
              ),
              metrics: metrics,
              onOpenPage: widget.onOpenPage,
            ),
            const Divider(height: 1, color: ChatColors.line),
            _LinkRow(
              link: _bookLink(t),
              metrics: metrics,
              onOpenPage: widget.onOpenPage,
            ),
          ],
        ),
      ),
    );
  }
}

/// The signed-in patient's own details.
class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.metrics});

  final ChatMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.of(context).session.state;
    final patient = session.user?.patient;
    if (patient == null) return const SizedBox.shrink();
    final uhid = patient.uhidFor(session.activeHospitalId);
    final details = [
      if (uhid != null && uhid.isNotEmpty) 'UHID $uhid',
      if (patient.age != null) '${patient.age}',
      ?patient.gender,
      ?patient.phone,
    ];
    return _CardFrame(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              patient.name,
              style: TextStyle(
                color: Colors.white,
                fontSize: metrics.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              details.join(' · '),
              semanticsLabel: '${t.myProfile}: ${details.join(', ')}',
              style: TextStyle(
                color: ChatColors.soft,
                fontSize: metrics.small + 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How to reach a person: the hospital's own phone number.
class SupportCard extends StatefulWidget {
  const SupportCard({super.key, required this.metrics});

  final ChatMetrics metrics;

  @override
  State<SupportCard> createState() => _SupportCardState();
}

class _SupportCardState extends State<SupportCard> {
  late final Future<SupportContact?> _contact = _load();

  Future<SupportContact?> _load() async {
    final services = AppScope.read(context);
    final hospital = services.session.activeHospitalId;
    return hospital == null ? null : services.chat.supportContact(hospital);
  }

  bool _isCopied = false;

  Future<void> _copy(String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (mounted) setState(() => _isCopied = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final metrics = widget.metrics;
    return FutureBuilder(
      future: _contact,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final phone = snapshot.data?.phone ?? '';
        final name = snapshot.data?.name ?? t.chatHuman;
        return _CardFrame(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.headset,
                  size: 18,
                  color: ChatColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: metrics.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SelectableText(
                        phone.isEmpty ? t.chatFrontDesk : phone,
                        style: TextStyle(
                          color: ChatColors.soft,
                          fontSize: metrics.text,
                        ),
                      ),
                    ],
                  ),
                ),
                if (phone.isNotEmpty)
                  IconButton(
                    onPressed: () => _copy(phone),
                    icon: Icon(
                      _isCopied ? LucideIcons.check : LucideIcons.copy,
                      size: 18,
                    ),
                    color: ChatColors.muted,
                    tooltip: _isCopied ? t.chatCopied : t.chatCopyPhone,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
