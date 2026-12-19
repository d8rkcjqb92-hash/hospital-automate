import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/staff_roster.dart';

/// Roles that may add a nurse (web Nurses `isAdmin`; the server checks).
const _nurseAdders = {'Admin', 'Hospital Manager'};

String rosterValueLabel(AppLocalizations t, String value) => switch (value) {
  'On Duty' => t.rosterOnDuty,
  'Off Duty' => t.rosterOffDuty,
  'Morning' => t.rosterMorning,
  'Evening' => t.rosterEvening,
  'Night' => t.rosterNight,
  _ => value,
};

/// `/nurses` for roles other than Nurse, and `/compounter`: the hospital's
/// nurses or compounders (web Nurses list and "Add Nurse"; web Compounder
/// list). A nurse signed in at `/nurses` gets their ward instead.
class StaffRosterScreen extends StatefulWidget {
  const StaffRosterScreen({super.key, required this.kind});

  final RosterKind kind;

  @override
  State<StaffRosterScreen> createState() => _StaffRosterScreenState();
}

class _StaffRosterScreenState extends State<StaffRosterScreen> {
  late final RecordLoader<List<RosterMember>> _loader = RecordLoader(
    () => AppScope.read(context).roster.members(widget.kind),
  );
  String _search = '';
  String? _notice;

  bool get _nurses => widget.kind == RosterKind.nurses;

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

  Future<void> _add() async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await _showNurseForm(context);
    if (saved == null || !mounted) return;
    setState(() => _notice = t.rosterAdded);
    await _loader.load();
  }

  bool _matches(RosterMember m) {
    final q = _search.trim().toLowerCase();
    return q.isEmpty ||
        [m.name, m.department, m.phone].any((v) => v.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.read(context).session.state;
    final hospital = session.activeHospital?.name ?? '';
    final canAdd = _nurses && _nurseAdders.contains(session.activeRole);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: _nurses ? t.navNurses : t.navCompounder,
          description: _nurses
              ? t.rosterNursesIntro(hospital)
              : t.rosterCompoundersIntro(hospital),
          actions: [
            if (canAdd)
              HmsButton(
                key: const ValueKey('roster-add'),
                label: t.rosterAddNurse,
                icon: LucideIcons.userPlus,
                onPressed: _add,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_notice != null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x4),
        ],
        HmsSearchField(
          key: const ValueKey('roster-search'),
          hint: t.rosterSearchHint,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x3),
        RecordSection<List<RosterMember>>(
          loader: _loader,
          builder: (context, rows) => _list(t, rows),
        ),
      ],
    );
  }

  Widget _list(AppLocalizations t, List<RosterMember> rows) {
    final shown = rows.where(_matches).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.rosterOnDutyCount(
            '${rows.where((m) => m.onDuty).length}',
            '${rows.length}',
          ),
          style: AppTypography.small(),
        ),
        const SizedBox(height: AppSpacing.x3),
        HmsCard(
          child: shown.isEmpty
              ? HmsEmptyState(
                  compact: true,
                  icon: LucideIcons.users,
                  title: rows.isEmpty ? t.rosterNone : t.rosterNoMatch,
                )
              : HmsDividedColumn(children: [for (final m in shown) _row(t, m)]),
        ),
      ],
    );
  }

  Widget _row(AppLocalizations t, RosterMember m) => Padding(
    padding: AppSpacing.cardRow,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.name, style: AppTypography.body(weight: FontWeight.w600)),
              if (_nurses)
                Text(
                  [
                    if (m.department.isNotEmpty) m.department,
                    if (m.shift.isNotEmpty) rosterValueLabel(t, m.shift),
                    if (m.qualification.isNotEmpty) m.qualification,
                  ].join(' · '),
                  style: AppTypography.small(),
                ),
              if (m.phone.isNotEmpty)
                Text(m.phone, style: AppTypography.small()),
            ],
          ),
        ),
        if (m.status.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.x2),
          StatusBadge(
            status: m.onDuty ? 'Active' : 'Inactive',
            label: rosterValueLabel(t, m.status),
          ),
        ],
      ],
    ),
  );
}

Future<RosterMember?> _showNurseForm(BuildContext context) {
  final t = context.l10n;
  final hospital =
      AppScope.read(context).session.state.activeHospital?.name ?? '';
  final form = GlobalKey<_NurseFormState>();
  final saving = ValueNotifier(false);
  return showHmsModal<RosterMember>(
    context,
    title: t.rosterAddNurse,
    description: t.rosterAddNurseTo(hospital),
    body: _NurseForm(key: form, saving: saving),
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
          key: const ValueKey('nurse-save'),
          label: t.rosterAddNurse,
          surface: HmsSurface.card,
          onPressed: busy ? null : () => form.currentState?.submit(),
        ),
      ),
    ],
  ).whenComplete(saving.dispose);
}

class _NurseForm extends StatefulWidget {
  const _NurseForm({super.key, required this.saving});

  final ValueNotifier<bool> saving;

  @override
  State<_NurseForm> createState() => _NurseFormState();
}

class _NurseFormState extends State<_NurseForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String _department = nurseDepartments.first;
  String _shift = nurseShifts.first;
  String _qualification = nurseQualifications.first;
  String _status = rosterStatuses.first;
  DateTime? _joining;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final t = context.l10n;
    if (_name.text.trim().isEmpty) {
      setState(() => _error = t.rosterNameRequired);
      return;
    }
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return;
    setState(() => _error = null);
    widget.saving.value = true;
    try {
      final saved = await services.roster.addNurse(
        NurseDraft(
          name: _name.text,
          phone: _phone.text,
          email: _email.text,
          department: _department,
          shift: _shift,
          qualification: _qualification,
          joiningDate: _joining,
          status: _status,
        ),
        hospitalId,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = t.rosterNotAdded(bookingErrorMessage(t, error)),
        );
      }
    } finally {
      if (mounted) widget.saving.value = false;
    }
  }

  Widget _choice(
    String key,
    String label,
    String value,
    List<String> options,
    ValueChanged<String> onChanged,
  ) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: DropdownButtonFormField<String>(
        key: ValueKey(key),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final o in options)
            DropdownMenuItem(value: o, child: Text(rosterValueLabel(t, o))),
        ],
        onChanged: (v) => setState(() => onChanged(v ?? value)),
      ),
    );
  }

  Future<void> _pickJoining() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joining ?? now,
      firstDate: DateTime(now.year - 60),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) setState(() => _joining = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    const gap = SizedBox(height: AppSpacing.x3);
    final joining = _joining;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        HmsTextField(
          key: const ValueKey('nurse-name'),
          label: t.rosterNurseName,
          controller: _name,
          required: true,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('nurse-phone'),
          label: t.ptPhone,
          controller: _phone,
          keyboardType: TextInputType.phone,
        ),
        gap,
        HmsTextField(
          key: const ValueKey('nurse-email'),
          label: t.drLoginEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        gap,
        _choice(
          'nurse-department',
          t.rosterDepartment,
          _department,
          nurseDepartments,
          (v) => _department = v,
        ),
        _choice(
          'nurse-shift',
          t.rosterShift,
          _shift,
          nurseShifts,
          (v) => _shift = v,
        ),
        _choice(
          'nurse-qualification',
          t.rosterQualification,
          _qualification,
          nurseQualifications,
          (v) => _qualification = v,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.x3),
          child: HmsButton(
            key: const ValueKey('nurse-joining'),
            label:
                '${t.rosterJoiningDate}: '
                '${joining == null ? t.docNotSet : formatDay(t, joining)}',
            icon: LucideIcons.calendarDays,
            variant: HmsButtonVariant.secondary,
            surface: HmsSurface.card,
            onPressed: _pickJoining,
          ),
        ),
        _choice(
          'nurse-status',
          t.status,
          _status,
          rosterStatuses,
          (v) => _status = v,
        ),
      ],
    );
  }
}
