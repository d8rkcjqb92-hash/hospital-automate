import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../patient/ui/patient_ui.dart' show DetailRow;
import '../data/patient_record.dart';
import '../data/reception_repository.dart' show minRemovalReason;

/// What the desk chose in the patient details sheet.
enum PatientChoice { edit, remove }

/// Web "Patient details": the full record, with Close and, for a role that
/// may change patients (Patients.Edit), Remove and Edit.
Future<PatientChoice?> showPatientDetails(
  BuildContext context,
  PatientRecord r, {
  required bool canEdit,
}) {
  final t = context.l10n;
  String joined(List<String> fields, String sep) => [
    for (final f in fields)
      if (r[f].trim().isNotEmpty) r[f].trim(),
  ].join(sep);
  final emergency = [
    r[PatientField.emergencyName].trim(),
    if (r[PatientField.emergencyRelation].trim().isNotEmpty)
      '(${r[PatientField.emergencyRelation].trim()})',
    r[PatientField.emergencyPhone].trim(),
  ].where((v) => v.isNotEmpty).join(' ');
  final idType = r[PatientField.idType].trim();
  final last4 = r[PatientField.idLast4].trim();
  final age = r[PatientField.age].trim();
  return showHmsModal<PatientChoice>(
    context,
    title: t.ptDetails,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          r[PatientField.name],
          style: AppTypography.body(weight: FontWeight.w600),
        ),
        Text(
          r.uhid ?? t.ptNotIssued,
          style: AppTypography.small(color: AppColors.onCardMuted),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsDividedColumn(
          children: [
            DetailRow(label: 'UHID', value: r.uhid ?? t.ptNotIssued),
            DetailRow(
              label: t.ageLabel,
              value: age.isEmpty ? null : t.ageYears(age),
            ),
            DetailRow(label: t.gender, value: r[PatientField.gender]),
            DetailRow(label: t.mobileNumber, value: r[PatientField.phone]),
            DetailRow(
              label: t.reasonForVisit,
              value: r[PatientField.condition],
            ),
            DetailRow(label: t.dateOfBirth, value: r[PatientField.dateOfBirth]),
            DetailRow(
              label: t.ptMaritalStatus,
              value: r[PatientField.maritalStatus],
            ),
            DetailRow(
              label: t.hospAddress,
              value: joined(const [
                PatientField.addressLine,
                PatientField.city,
                PatientField.district,
                PatientField.state,
                PatientField.pincode,
              ], ', '),
            ),
            DetailRow(
              label: t.ptIdLabel,
              value: idType.isEmpty
                  ? null
                  : t.ptIdEnding(idType, last4.isEmpty ? '—' : last4),
            ),
            DetailRow(
              label: t.ptPayer,
              value: joined(const [
                PatientField.payerType,
                PatientField.payerName,
                PatientField.policyNumber,
              ], ' · '),
            ),
            DetailRow(label: t.emergencyContact, value: emergency),
          ],
        ),
      ],
    ),
    actions: (dialogContext) => [
      if (canEdit)
        HmsButton(
          key: const ValueKey('patient-remove'),
          label: t.ptRemove,
          icon: LucideIcons.trash2,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: () =>
              Navigator.of(dialogContext).pop(PatientChoice.remove),
        ),
      HmsButton(
        key: const ValueKey('patient-close'),
        label: t.close,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      if (canEdit)
        HmsButton(
          key: const ValueKey('patient-edit'),
          label: t.ptEdit,
          icon: LucideIcons.pencil,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(dialogContext).pop(PatientChoice.edit),
        ),
    ],
  );
}

/// Web RemoveRecordDialog for a patient: a reason of at least
/// [minRemovalReason] letters and the patient's name typed to confirm.
/// Returns the reason, or null when kept.
Future<String?> askRemovalReason(BuildContext context, PatientRecord r) {
  final t = context.l10n;
  final ready = ValueNotifier<String?>(null);
  return showHmsModal<String>(
    context,
    title: t.ptRemoveTitle,
    description: t.ptRemoveMessage(r[PatientField.name], r.uhid ?? '—'),
    body: _RemoveFields(name: r[PatientField.name], ready: ready),
    actions: (dialogContext) => [
      HmsButton(
        label: t.cancel,
        variant: HmsButtonVariant.secondary,
        surface: HmsSurface.card,
        onPressed: () => Navigator.of(dialogContext).pop(),
      ),
      ValueListenableBuilder<String?>(
        valueListenable: ready,
        builder: (_, reason, _) => HmsButton(
          key: const ValueKey('remove-confirm'),
          label: t.ptRemove,
          variant: HmsButtonVariant.danger,
          surface: HmsSurface.card,
          onPressed: reason == null
              ? null
              : () => Navigator.of(dialogContext).pop(reason),
        ),
      ),
    ],
  ).whenComplete(ready.dispose);
}

class _RemoveFields extends StatefulWidget {
  const _RemoveFields({required this.name, required this.ready});

  final String name;

  /// The trimmed reason once both fields are filled in right, else null.
  final ValueNotifier<String?> ready;

  @override
  State<_RemoveFields> createState() => _RemoveFieldsState();
}

class _RemoveFieldsState extends State<_RemoveFields> {
  final _reason = TextEditingController();
  final _typed = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reason.addListener(_check);
    _typed.addListener(_check);
  }

  @override
  void dispose() {
    _reason.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _check() {
    final reason = _reason.text.trim();
    final named =
        _typed.text.trim().toLowerCase() == widget.name.trim().toLowerCase();
    widget.ready.value = reason.length >= minRemovalReason && named
        ? reason
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.ptRemoveKept, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('remove-reason'),
          label: t.ptRemoveReason,
          controller: _reason,
          required: true,
          placeholder: t.ptRemoveReasonHint,
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(
          key: const ValueKey('remove-name'),
          label: t.ptRemoveTypeName,
          controller: _typed,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
