import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
import '../data/nursing_models.dart';
import 'ward_patient_screen.dart';

/// Web Nurses tab "Patient Assessment": the nurse's shift assessments (plan
/// of care) for this patient, newest first, and a new one.
class WardAssessmentSection extends StatefulWidget {
  const WardAssessmentSection({super.key, required this.ward});

  final WardContext ward;

  @override
  State<WardAssessmentSection> createState() => _WardAssessmentSectionState();
}

class _WardAssessmentSectionState extends State<WardAssessmentSection> {
  WardContext get _w => widget.ward;
  late final RecordLoader<List<NursingAssessment>> _loader = RecordLoader(
    () async => [
      for (final a in await _w.repository.assessments(_w.patient.id))
        if (a.type == NursingAssessment.shiftType) a,
    ],
  );
  String? _notice;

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

  Future<void> _new() async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await _showAssessmentForm(context, _w);
    if (saved == null || !mounted) return;
    setState(() => _notice = t.wardAssessSaved);
    await _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.wardAssessTitle,
            description: t.wardAssessHint,
            icon: LucideIcons.stethoscope,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_notice != null) ...[
                  HmsAlert(tone: AlertTone.success, title: _notice!),
                  const SizedBox(height: AppSpacing.x3),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: HmsButton(
                    key: const ValueKey('assess-new'),
                    label: t.wardAssessNew,
                    icon: LucideIcons.plus,
                    size: HmsButtonSize.small,
                    surface: HmsSurface.card,
                    onPressed: _new,
                  ),
                ),
              ],
            ),
          ),
          RecordSection<List<NursingAssessment>>(
            loader: _loader,
            builder: (context, rows) => rows.isEmpty
                ? HmsEmptyState(compact: true, title: t.wardAssessNone)
                : HmsDividedColumn(
                    children: [
                      for (final a in rows)
                        Padding(
                          padding: AppSpacing.cardRow,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.planOfCare ?? '—',
                                style: AppTypography.body(),
                              ),
                              Text(
                                [
                                  formatDateTime(t, a.assessedAt),
                                  ?a.nurseName,
                                ].join(' · '),
                                style: AppTypography.small(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

Future<NursingAssessment?> _showAssessmentForm(
  BuildContext context,
  WardContext ward,
) {
  final t = context.l10n;
  final form = GlobalKey<_AssessmentFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<NursingAssessment>(
    context,
    title: t.wardAssessNewTitle,
    description: ward.identity(t),
    body: _AssessmentForm(key: form, ward: ward, saving: saving),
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
          key: const ValueKey('assess-save'),
          label: t.adminSave,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _AssessmentForm extends StatefulWidget {
  const _AssessmentForm({super.key, required this.ward, required this.saving});

  final WardContext ward;
  final ValueNotifier<bool> saving;

  @override
  State<_AssessmentForm> createState() => _AssessmentFormState();
}

class _AssessmentFormState extends State<_AssessmentForm> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    if (_text.text.trim().isEmpty) {
      setState(() => _error = t.wardAssessRequired);
      return;
    }
    setState(() => _error = null);
    widget.saving.value = true;
    final w = widget.ward;
    try {
      final saved = await w.repository.addShiftAssessment(
        hospitalId: w.hospitalId,
        patientId: w.patient.id,
        admissionId: w.currentAdmission?.id,
        planOfCare: _text.text,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = t.wardAssessNotSaved(bookingErrorMessage(t, error)),
        );
      }
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        HmsTextField(
          key: const ValueKey('assess-text'),
          label: t.wardAssessField,
          controller: _text,
          required: true,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
