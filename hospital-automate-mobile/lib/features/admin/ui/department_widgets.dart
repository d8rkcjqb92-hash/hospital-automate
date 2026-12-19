import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../emergency/data/emergency_models.dart' show DoctorOption;
import '../../hospital/data/hospital_models.dart';
import 'staff_admin_widgets.dart' show ChoiceWrap, adminErrorMessage;

/// The three counters above the list (Departments.jsx).
class DepartmentTotals extends StatelessWidget {
  const DepartmentTotals({super.key, required this.departments});

  final List<Department> departments;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget box(String label, int value, Color color) => Expanded(
      child: HmsCard(
        padding: const EdgeInsets.all(AppSpacing.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.small()),
            const SizedBox(height: AppSpacing.x1),
            Text('$value', style: AppTypography.statValue(color: color)),
          ],
        ),
      ),
    );
    final doctors = departments.fold<int>(
      0,
      (sum, d) => sum + (d.doctors ?? 0),
    );
    return Row(
      children: [
        box(t.deptTotal, departments.length, AppColors.onCard),
        const SizedBox(width: AppSpacing.x3),
        box(
          t.usersActive,
          departments.where((d) => d.isActive).length,
          AppColors.green500,
        ),
        const SizedBox(width: AppSpacing.x3),
        box(t.deptDoctorsAssigned, doctors, AppColors.brand200),
      ],
    );
  }
}

/// Add or edit one department in a sheet; resolves to what to save, or
/// null when closed. [onSave] runs while the sheet stays open so a refusal
/// is shown in it, as the web's modal does.
Future<bool> showDepartmentForm(
  BuildContext context, {
  Department? editing,
  required List<DoctorOption> doctors,
  required Future<void> Function(DepartmentDraft draft) onSave,
}) async {
  final t = context.l10n;
  final saved = await showHmsModal<bool>(
    context,
    title: editing == null ? t.deptAddTitle : t.deptEditTitle,
    body: _DepartmentForm(editing: editing, doctors: doctors, onSave: onSave),
  );
  return saved ?? false;
}

class _DepartmentForm extends StatefulWidget {
  const _DepartmentForm({
    required this.editing,
    required this.doctors,
    required this.onSave,
  });

  final Department? editing;
  final List<DoctorOption> doctors;
  final Future<void> Function(DepartmentDraft draft) onSave;

  @override
  State<_DepartmentForm> createState() => _DepartmentFormState();
}

class _DepartmentFormState extends State<_DepartmentForm> {
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _code = TextEditingController(text: widget.editing?.code);
  late final _description = TextEditingController(
    text: widget.editing?.description,
  );
  late int? _head = widget.editing?.headId;
  late bool _active = widget.editing?.isActive ?? true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = t.deptNameRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        DepartmentDraft(
          name: _name.text.trim(),
          code: _code.text.trim().toUpperCase(),
          headId: _head,
          description: _description.text,
          isActive: _active,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = adminErrorMessage(t, error, t.deptSaveFailed);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        HmsTextField(label: t.deptName, controller: _name, required: true),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(label: t.deptCode, controller: _code, maxLength: 20),
        const SizedBox(height: AppSpacing.x3),
        Text(t.deptHeadOf, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<int?>(
          options: [
            (null, t.deptNotAssigned),
            for (final d in widget.doctors) (d.id, d.name),
          ],
          selected: _head,
          onSelected: (id) => setState(() => _head = id),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsTextField(label: t.deptDescriptionField, controller: _description),
        const SizedBox(height: AppSpacing.x3),
        Text(t.deptStatus, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<bool>(
          options: [(true, t.usersActive), (false, t.usersInactive)],
          selected: _active,
          onSelected: (active) => setState(() => _active = active),
        ),
        const SizedBox(height: AppSpacing.x5),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            HmsButton(
              label: t.cancel,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).pop(false),
            ),
            HmsButton(
              label: widget.editing == null ? t.deptAddTitle : t.deptUpdate,
              surface: HmsSurface.card,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ],
    );
  }
}
