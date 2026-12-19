import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/security/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../admin/ui/staff_admin_widgets.dart' show FilterMenu;
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../emergency/data/emergency_models.dart' show DoctorOption;
import '../../patient/data/appointment_models.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import 'appointment_form.dart';

/// Which bookings the list holds: the chosen day (as before), or the web's
/// "Upcoming" and "All dates".
enum DeskRange { day, upcoming, all }

/// What the desk chose in the details sheet.
enum _DetailChoice { edit, cancel, delete }

/// `/appointments` for the front desk: the day's bookings, each with its
/// status; a booking for today is checked in here, which issues its queue
/// token (the server returns the same token if it was already issued).
/// Web parity (Appointments.jsx): book, view, edit, cancel and delete, with
/// search, doctor, status and date filters.
class ReceptionAppointmentsScreen extends StatefulWidget {
  const ReceptionAppointmentsScreen({super.key, this.now});

  final DateTime Function()? now;

  @override
  State<ReceptionAppointmentsScreen> createState() =>
      _ReceptionAppointmentsScreenState();
}

class _ReceptionAppointmentsScreenState
    extends State<ReceptionAppointmentsScreen> {
  late DateTime _day = today(widget.now);
  DeskRange _range = DeskRange.day;
  late final SessionState _session = AppScope.read(context).session.state;
  late final RecordLoader<List<Appointment>> _loader = RecordLoader(
    () =>
        AppScope.read(context).doctor
            .appointments(date: _range == DeskRange.day ? _day : null),
  );
  final Set<int> _busy = {};
  String? _notice;
  String? _error;

  // Web filters: search, doctor and status ('' = all).
  String _search = '';
  String _doctor = '';
  String _status = '';

  /// Null until loaded; stays null when the list could not be loaded.
  List<DoctorOption>? _doctors;

  @override
  void initState() {
    super.initState();
    _loader.load();
    _loadDoctors();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final rows = await AppScope.read(context).reception.doctors();
      if (mounted) setState(() => _doctors = rows);
    } on Object {
      // The form says the doctors could not be loaded; booking waits.
      if (mounted) setState(() => _doctors = null);
    }
  }

  void _clearMessages() {
    _notice = null;
    _error = null;
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: _day.subtract(const Duration(days: 365)),
      lastDate: _day.add(const Duration(days: 365)),
    );
    if (picked == null || (picked == _day && _range == DeskRange.day)) return;
    setState(() {
      _day = picked;
      _range = DeskRange.day;
      _clearMessages();
    });
    await _loader.load();
  }

  Future<void> _setRange(DeskRange range) async {
    if (range == _range) return;
    setState(() {
      _range = range;
      if (range == DeskRange.day) _day = today(widget.now);
      _clearMessages();
    });
    await _loader.load();
  }

  Future<void> _checkIn(Appointment appointment) async {
    if (_busy.contains(appointment.id)) return;
    final t = context.l10n;
    setState(() {
      _busy.add(appointment.id);
      _clearMessages();
    });
    try {
      final token = await AppScope.read(context).reception
          .checkIn(appointment.id);
      if (mounted) {
        setState(
          () => _notice = t.receptionCheckedIn(
            appointment.patientName ?? '',
            '${token.tokenNumber ?? '—'}',
          ),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _busy.remove(appointment.id));
    }
    await _loader.load();
  }

  Future<void> _openForm({Appointment? editing}) async {
    final t = context.l10n;
    setState(_clearMessages);
    final saved = await showAppointmentForm(
      context,
      doctors: _doctors,
      day: _range == DeskRange.day ? _day : today(widget.now),
      today: today(widget.now),
      editing: editing,
    );
    if (saved == null || !mounted) return;
    setState(() => _notice = editing == null ? t.apptBooked : t.apptUpdated);
    await _loader.load();
  }

  Future<void> _openDetails(Appointment a) async {
    final choice = await _showDetails(
      context,
      a,
      canChange: _session.can('Appointments', 'Edit'),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _DetailChoice.edit:
        await _openForm(editing: a);
      case _DetailChoice.cancel:
        await _change(a, delete: false);
      case _DetailChoice.delete:
        await _change(a, delete: true);
    }
  }

  /// Cancels or deletes [a] after asking; the list changes only after the
  /// server has done it (web Appointments `runConfirmed`).
  Future<void> _change(Appointment a, {required bool delete}) async {
    final t = context.l10n;
    final patient = a.patientName ?? t.patientLabel;
    final when = formatDay(t, a.date);
    final time = a.time ?? '—';
    final confirmed = await showHmsConfirm(
      context,
      title: delete ? t.apptDeleteTitle : t.apptCancelTitle,
      message: delete
          ? t.apptDeleteMessage(patient, when, time)
          : t.apptCancelMessage(patient, when, time),
      confirmLabel: delete ? t.apptDelete : t.apptCancel,
      cancelLabel: t.apptKeep,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final reception = AppScope.read(context).reception;
    setState(_clearMessages);
    try {
      if (delete) {
        await reception.deleteAppointment(a.id);
      } else {
        await reception.cancelAppointment(a.id);
      }
      if (mounted) {
        setState(() => _notice = delete ? t.apptDeleted : t.apptCancelled);
      }
    } on Object catch (error) {
      if (mounted) {
        final reason = bookingErrorMessage(t, error);
        setState(
          () => _error = delete
              ? t.apptNotDeleted(reason)
              : t.apptNotCancelled(reason),
        );
      }
    }
    await _loader.load();
  }

  bool _matches(Appointment a) {
    final query = _search.trim().toLowerCase();
    final inSearch =
        query.isEmpty ||
        (a.patientName ?? '').toLowerCase().contains(query) ||
        a.ref.toLowerCase().contains(query) ||
        (a.contact ?? '').contains(_search.trim());
    final inDoctor = _doctor.isEmpty || a.doctorName == _doctor;
    final day0 = today(widget.now);
    final inRange =
        _range != DeskRange.upcoming ||
        (a.date != null && !a.date!.isBefore(day0));
    return inSearch && inDoctor && inRange;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final day0 = today(widget.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navAppointments,
          description: t.receptionAppointmentsIntro,
          actions: [
            if (_session.can('Appointments', 'Add'))
              HmsButton(
                key: const ValueKey('appt-new'),
                label: t.apptNew,
                icon: LucideIcons.calendarPlus,
                onPressed: () => _openForm(),
              ),
            HmsButton(
              label: formatDay(t, _day),
              icon: LucideIcons.calendarDays,
              variant: HmsButtonVariant.secondary,
              onPressed: _pickDay,
            ),
          ],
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
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final (range, label) in [
              (
                DeskRange.day,
                _day == day0 ? t.filterToday : formatDay(t, _day),
              ),
              (DeskRange.upcoming, t.filterUpcoming),
              (DeskRange.all, t.apptAllDates),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _range == range,
                onSelected: (_) => _setRange(range),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsSearchField(
          key: const ValueKey('appt-search'),
          hint: t.apptSearchHint,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x4),
        RecordSection<List<Appointment>>(
          loader: _loader,
          builder: (context, rows) => _list(t, rows, day0),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations t, List<Appointment> rows, DateTime day0) {
    final base = rows.where(_matches).toList();
    final shown = [
      for (final a in base)
        if (_status.isEmpty || a.status == _status) a,
    ]..sort((a, b) => a.sortKey.compareTo(b.sortKey));
    final doctorNames = {
      ...?_doctors?.map((d) => d.name),
      for (final a in rows)
        if (a.doctorName?.isNotEmpty ?? false) a.doctorName!,
    }.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            FilterMenu<String>(
              key: const ValueKey('appt-status'),
              value: _status,
              options: [
                ('', t.apptStatusCount(t.filterAll, '${base.length}')),
                for (final s in AppointmentStatus.all)
                  (
                    s,
                    t.apptStatusCount(
                      statusLabel(t, s),
                      '${base.where((a) => a.status == s).length}',
                    ),
                  ),
              ],
              onSelected: (s) => setState(() => _status = s),
            ),
            FilterMenu<String>(
              key: const ValueKey('appt-doctor-filter'),
              value: _doctor,
              options: [
                ('', t.apptAllDoctors),
                for (final name in doctorNames) (name, name),
              ],
              onSelected: (d) => setState(() => _doctor = d),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (rows.isEmpty)
          HmsCard(child: HmsEmptyState(title: t.receptionNoAppointments))
        else if (shown.isEmpty)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.calendarDays,
              title: t.apptNoMatch,
              description: t.apptNoMatchHint,
            ),
          )
        else
          HmsCard(
            child: HmsDividedColumn(
              children: [for (final a in shown) _row(t, a, day0)],
            ),
          ),
        const SizedBox(height: AppSpacing.x2),
        Text(
          t.apptShowing('${shown.length}', '${rows.length}'),
          style: AppTypography.small(color: AppColors.onCardMuted),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, Appointment a, DateTime day0) {
    // Checking in issues a queue token: roles that may move the queue.
    final canCheckIn =
        a.date == day0 &&
        a.status == AppointmentStatus.scheduled &&
        _session.can('Queue', 'Edit');
    return InkWell(
      key: ValueKey('appt-row-${a.id}'),
      onTap: () => _openDetails(a),
      child: Padding(
        padding: AppSpacing.cardRow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.patientName ?? '—',
                        style: AppTypography.body(weight: FontWeight.w600),
                      ),
                      Text(
                        [
                          if (_range != DeskRange.day) formatDay(t, a.date),
                          ?a.time,
                          a.ref,
                          ?a.doctorName,
                          if (a.contact?.isNotEmpty ?? false) a.contact!,
                        ].join(' · '),
                        style: AppTypography.small(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.x2),
                StatusBadge(status: a.status),
              ],
            ),
            // Below the details, so a large text size still fits the row.
            if (canCheckIn) ...[
              const SizedBox(height: AppSpacing.x2),
              Align(
                alignment: Alignment.centerRight,
                child: HmsButton(
                  key: ValueKey('check-in-${a.id}'),
                  label: t.receptionCheckIn,
                  size: HmsButtonSize.small,
                  surface: HmsSurface.card,
                  loading: _busy.contains(a.id),
                  onPressed: _busy.contains(a.id) ? null : () => _checkIn(a),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Web "Appointment details": the booking, with Delete, and Cancel and Edit
/// while it is still open.
Future<_DetailChoice?> _showDetails(
  BuildContext context,
  Appointment a, {
  required bool canChange,
}) {
  final t = context.l10n;
  final hospital = AppScope.read(context).session.state.activeHospital?.name;
  return showHmsModal<_DetailChoice>(
    context,
    title: t.apptDetails,
    description: a.ref,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.clock, size: 18, color: AppColors.brand600),
            const SizedBox(width: AppSpacing.x2),
            Expanded(
              child: Text(
                '${formatDay(t, a.date)} · ${a.time ?? '—'}',
                style: AppTypography.body(weight: FontWeight.w600),
              ),
            ),
            StatusBadge(status: a.status),
          ],
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsDividedColumn(
          children: [
            DetailRow(label: t.patientLabel, value: a.patientName),
            DetailRow(label: t.doctor, value: a.doctorName),
            DetailRow(label: t.apptMobile, value: a.contact),
            DetailRow(label: t.apptVillage, value: a.village),
            DetailRow(label: t.hospital, value: hospital),
            DetailRow(label: t.reasonForVisit, value: a.reason),
          ],
        ),
      ],
    ),
    actions: (dialogContext) => [
      // Only a role that may change bookings gets Delete, Cancel and Edit.
      if (!canChange)
        HmsButton(
          label: context.l10n.close,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      if (canChange)
        HmsButton(
          key: const ValueKey('appt-delete'),
          label: t.apptDelete,
          icon: LucideIcons.trash2,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: () =>
              Navigator.of(dialogContext).pop(_DetailChoice.delete),
        ),
      if (canChange && !a.isClosed) ...[
        HmsButton(
          key: const ValueKey('appt-cancel'),
          label: t.apptCancel,
          icon: LucideIcons.ban,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () =>
              Navigator.of(dialogContext).pop(_DetailChoice.cancel),
        ),
        HmsButton(
          key: const ValueKey('appt-edit'),
          label: t.apptEdit,
          icon: LucideIcons.pencil,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(_DetailChoice.edit),
        ),
      ],
    ],
  );
}
