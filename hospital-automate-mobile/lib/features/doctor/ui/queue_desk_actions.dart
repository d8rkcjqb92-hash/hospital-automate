import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../patient/data/appointment_models.dart';
import '../../patient/data/record_models.dart';

/// The front desk's header calls on the queue board (web queue.jsx).
enum DeskCall { callNext, issue }

/// Today's booked appointments that have no queue token yet, in the order
/// the server lists them (earliest first).
List<Appointment> issueableAppointments(
  List<Appointment> booked,
  List<QueueToken> tokens,
) {
  final withToken = {for (final token in tokens) ?token.appointmentId};
  return [
    for (final appointment in booked)
      if (appointment.status == AppointmentStatus.scheduled &&
          !withToken.contains(appointment.id))
        appointment,
  ];
}

/// Why a desk call failed. The server's own sentence wins; its plain
/// `detail` answers are not read into [ApiException.serverMessage], so the
/// usual refusals get their own words.
String deskErrorMessage(
  AppLocalizations t,
  Object error, {
  String? conflict,
  String? notFound,
}) {
  if (error is! ApiException) return t.errorUnknown;
  final server = error.serverMessage;
  if (server != null) return server;
  return switch (error.kind) {
    ApiErrorKind.conflict when conflict != null => conflict,
    ApiErrorKind.notFound when notFound != null => notFound,
    _ => apiErrorMessage(t, error),
  };
}

/// Web IssueTokenDialog: the desk picks which booked appointment checks in,
/// seeing who it is for, when and with which doctor. Null when cancelled.
Future<Appointment?> chooseAppointmentToIssue(
  BuildContext context,
  List<Appointment> appointments,
) async {
  final t = context.l10n;
  final chosen = ValueNotifier<Appointment>(appointments.first);
  try {
    return await showHmsModal<Appointment>(
      context,
      title: t.queueIssueTitle,
      description: t.queueIssueIntro,
      body: _IssueChoice(appointments: appointments, chosen: chosen),
      actions: (dialogContext) => [
        HmsButton(
          label: t.cancel,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
        ValueListenableBuilder<Appointment>(
          valueListenable: chosen,
          builder: (_, selected, _) => HmsButton(
            key: const ValueKey('queue-issue-confirm'),
            label: t.queueIssueFor(selected.patientName ?? t.patientLabel),
            icon: LucideIcons.ticket,
            surface: HmsSurface.card,
            onPressed: () => Navigator.of(dialogContext).pop(selected),
          ),
        ),
      ],
    );
  } finally {
    chosen.dispose();
  }
}

class _IssueChoice extends StatelessWidget {
  const _IssueChoice({required this.appointments, required this.chosen});

  final List<Appointment> appointments;
  final ValueNotifier<Appointment> chosen;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return ValueListenableBuilder<Appointment>(
      valueListenable: chosen,
      builder: (context, selected, _) => RadioGroup<int>(
        groupValue: selected.id,
        onChanged: (id) =>
            chosen.value = appointments.firstWhere((a) => a.id == id),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final appointment in appointments)
              RadioListTile<int>(
                key: ValueKey('issue-appointment-${appointment.id}'),
                value: appointment.id,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  appointment.patientName ?? t.patientLabel,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        appointment.time ?? '—',
                        ?appointment.doctorName,
                      ].join(' · '),
                      style: AppTypography.small(),
                    ),
                    if (appointment.reason?.isNotEmpty ?? false)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.x1),
                        child: Text(
                          appointment.reason!,
                          style: AppTypography.small(
                            color: AppColors.onCardMuted,
                          ),
                        ),
                      ),
                  ],
                ),
                secondary: Text(
                  'A${'${appointment.id}'.padLeft(3, '0')}',
                  style: AppTypography.small(color: AppColors.onCardMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
