import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../hospital/data/hospital_models.dart';
import '../../operations/ops_ui.dart' show ToneBadge;
import 'admin_dashboard_screen.dart' show AdminRoutes;
import 'staff_admin_widgets.dart';
import 'ward_beds_form.dart';

/// HospitalSetup.jsx: a hospital in four steps (the hospital itself, its
/// departments, wards with beds, staff invitations). The server checks
/// every change; only an Admin may add a hospital.
class HospitalSetupScreen extends StatefulWidget {
  const HospitalSetupScreen({super.key});

  @override
  State<HospitalSetupScreen> createState() => _HospitalSetupScreenState();
}

/// Where switching the app to a just-created hospital stands.
enum _Switch {
  /// No hospital was created here: the wizard follows the acting hospital.
  none,
  switching,
  done,

  /// The session reload failed; the steps still name the new hospital.
  failed,

  /// The reload worked but this login is not a member of the new hospital,
  /// so the server would refuse its departments, wards and staff.
  notMember,
}

class _HospitalSetupScreenState extends State<HospitalSetupScreen> {
  late final _services = AppScope.read(context);
  int _step = 0;
  int? _createdId;
  String? _createdName;
  _Switch _switch = _Switch.none;
  List<Department> _departments = const [];
  List<Ward> _wards = const [];
  int _invited = 0;
  String? _loadError;

  /// The hospital [_departments] and [_wards] belong to (or are loading for).
  int? _listedFor;

  /// Every read and write of steps 2-4 names this hospital explicitly: the
  /// one created here, else the acting one. It never follows the acting
  /// hospital once a hospital was created, so a failed or late session
  /// switch cannot send them to another hospital.
  int? get _hospitalId => _createdId ?? _services.session.activeHospitalId;

  @override
  void initState() {
    super.initState();
    // This page is not rebuilt on a hospital switch (it keeps its step), so
    // it follows the acting hospital itself until it creates one.
    _services.session.addListener(_onSessionChange);
    _loadStructure();
  }

  @override
  void dispose() {
    _services.session.removeListener(_onSessionChange);
    super.dispose();
  }

  void _onSessionChange() {
    if (!mounted) return;
    final followsActive = _createdId == null && _hospitalId != _listedFor;
    setState(() {
      if (followsActive) {
        _departments = const [];
        _wards = const [];
      }
    });
    if (followsActive) _loadStructure();
  }

  Future<void> _loadStructure() async {
    final hospitalId = _hospitalId;
    _listedFor = hospitalId;
    if (hospitalId == null) return;
    try {
      final results = await Future.wait<Object>([
        _services.hospital.departments(hospitalId: hospitalId),
        _services.hospital.wards(hospitalId: hospitalId),
      ]);
      // A newer target (a hospital created or switched to) wins.
      if (!mounted || hospitalId != _hospitalId) return;
      setState(() {
        _departments = results[0] as List<Department>;
        _wards = results[1] as List<Ward>;
        _loadError = null;
      });
    } catch (error) {
      if (mounted && hospitalId == _hospitalId) {
        setState(() => _loadError = apiErrorMessage(context.l10n, error));
      }
    }
  }

  Future<void> _onCreated(HospitalInfo hospital) async {
    // Move on at once, as on the web; the steps name the new hospital
    // themselves, so they do not wait for the session switch.
    setState(() {
      _createdId = hospital.id;
      _createdName = hospital.name;
      _step = 1;
      _departments = const [];
      _wards = const [];
      _loadError = null;
    });
    await Future.wait([_switchToCreated(), _loadStructure()]);
  }

  /// Reloads the session (it now holds the new membership) and makes the
  /// new hospital the acting one. A failure is shown with a retry.
  Future<void> _switchToCreated() async {
    final hospitalId = _createdId;
    if (hospitalId == null) return;
    setState(() => _switch = _Switch.switching);
    _Switch outcome;
    try {
      await _services.auth.reloadSession(hospitalId: hospitalId);
      outcome = _services.session.activeHospitalId == hospitalId
          ? _Switch.done
          : _Switch.notMember;
    } catch (_) {
      outcome = _Switch.failed;
    }
    if (mounted) setState(() => _switch = outcome);
  }

  /// The switch problem to show above the steps, if any.
  Widget? _switchNotice(AppLocalizations t, String hospital) =>
      switch (_switch) {
        _Switch.failed => HmsAlert(
          tone: AlertTone.danger,
          title: t.setupSwitchFailed(hospital),
          message: t.setupSwitchFailedBody(hospital),
          action: HmsButton(
            label: t.tryAgain,
            size: HmsButtonSize.small,
            variant: HmsButtonVariant.secondary,
            onPressed: _switchToCreated,
          ),
        ),
        _Switch.notMember => HmsAlert(
          tone: AlertTone.warning,
          title: t.setupNotMember(hospital),
          message: t.setupNotMemberBody,
        ),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.of(context).session.state;
    final hospitalName = _createdName ?? session.activeHospital?.name;
    final steps = [
      (t.setupStepHospital, LucideIcons.building2),
      (t.setupStepDepartments, LucideIcons.clipboardList),
      (t.setupStepWards, LucideIcons.bedDouble),
      (t.setupStepStaff, LucideIcons.userPlus),
    ];
    final last = _step == steps.length - 1;
    // Steps 2-4 need a hospital this login may administer.
    final hasHospital = _hospitalId != null && _switch != _Switch.notMember;
    final notice = _switchNotice(t, hospitalName ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.setupTitle, description: t.setupIntro),
        const SizedBox(height: AppSpacing.x4),
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final (index, (title, icon)) in steps.indexed)
              HmsButton(
                label: t.setupStepLabel('${index + 1}', title),
                icon: index < _step ? LucideIcons.check : icon,
                size: HmsButtonSize.small,
                variant: index == _step
                    ? HmsButtonVariant.primary
                    : HmsButtonVariant.secondary,
                onPressed: index > 0 && !hasHospital
                    ? null
                    : () => setState(() => _step = index),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (notice != null) ...[notice, const SizedBox(height: AppSpacing.x4)],
        if (_loadError != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _loadError!),
          const SizedBox(height: AppSpacing.x4),
        ],
        // Not a member of the new hospital: its steps would be refused.
        if (_step == 0 || hasHospital)
          HmsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HmsCardHeader(
                  title: steps[_step].$1,
                  icon: steps[_step].$2,
                  description: _step > 0 ? hospitalName : null,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.x5,
                    0,
                    AppSpacing.x5,
                    AppSpacing.x5,
                  ),
                  child: switch (_step) {
                    0 => _HospitalStep(
                      currentName: _createdId == null ? hospitalName : null,
                      allowNew: session.activeRole == 'Admin',
                      onCreated: _onCreated,
                    ),
                    1 => _DepartmentsStep(
                      hospitalId: _hospitalId!,
                      departments: _departments,
                      onChange: _loadStructure,
                    ),
                    2 => _WardsStep(
                      hospitalId: _hospitalId!,
                      wards: _wards,
                      onChange: _loadStructure,
                    ),
                    _ => InviteStaffCard(
                      departments: _departments,
                      onInvite: (invite) async {
                        final result = await _services.hospital.inviteStaff(
                          invite,
                          hospitalId: _hospitalId,
                        );
                        if (mounted) setState(() => _invited++);
                        return result;
                      },
                    ),
                  },
                ),
              ],
            ),
          ),
        if (last && _invited > 0) ...[
          const SizedBox(height: AppSpacing.x4),
          HmsAlert(
            title: _invited == 1
                ? t.setupInvitedOne
                : t.setupInvitedMany('$_invited'),
          ),
        ],
        const SizedBox(height: AppSpacing.x4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            HmsButton(
              label: t.setupBack,
              icon: LucideIcons.arrowLeft,
              variant: HmsButtonVariant.ghost,
              onPressed: _step == 0 ? null : () => setState(() => _step--),
            ),
            last
                ? HmsButton(
                    label: t.setupFinish,
                    icon: LucideIcons.check,
                    onPressed: () => context.go(AdminRoutes.dashboard),
                  )
                : HmsButton(
                    label: t.setupNext,
                    icon: LucideIcons.arrowRight,
                    onPressed: hasHospital
                        ? () => setState(() => _step++)
                        : null,
                  ),
          ],
        ),
      ],
    );
  }
}

/// Step 1: continue with the current hospital, or add a new one (Admin).
class _HospitalStep extends StatefulWidget {
  const _HospitalStep({
    required this.currentName,
    required this.allowNew,
    required this.onCreated,
  });

  final String? currentName;
  final bool allowNew;
  final Future<void> Function(HospitalInfo hospital) onCreated;

  @override
  State<_HospitalStep> createState() => _HospitalStepState();
}

class _HospitalStepState extends State<_HospitalStep> {
  late bool _creating = widget.currentName == null;
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  String _type = 'Private';
  bool _saving = false;
  String? _error;

  List<TextEditingController> get _all => [
    _name,
    _code,
    _phone,
    _email,
    _address,
    _city,
    _state,
  ];

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.l10n;
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (phone.isNotEmpty && phone.length != 10) {
      setState(() => _error = t.setupPhoneInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final created = await AppScope.read(context).hospital.saveHospital(
        HospitalDraft(
          name: _name.text.trim(),
          code: _code.text.trim(),
          phone: phone,
          type: _type,
          email: _email.text.trim(),
          address: _address.text.trim(),
          city: _city.text.trim(),
          state: _state.text.trim(),
        ),
      );
      await widget.onCreated(created);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = adminErrorMessage(t, error, t.setupCreateFailed),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final current = widget.currentName;
    if (!_creating && current != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.setupSettingUp(current), style: AppTypography.body()),
          if (widget.allowNew) ...[
            const SizedBox(height: AppSpacing.x4),
            Align(
              alignment: Alignment.centerLeft,
              child: HmsButton(
                label: t.setupAddNew,
                icon: LucideIcons.plus,
                variant: HmsButtonVariant.secondary,
                surface: HmsSurface.card,
                onPressed: () => setState(() => _creating = true),
              ),
            ),
          ],
        ],
      );
    }
    if (!widget.allowNew) {
      return HmsAlert(
        tone: AlertTone.warning,
        title: t.setupOnlyAdmin,
        message: t.setupOnlyAdminBody,
      );
    }
    const gap = SizedBox(height: AppSpacing.x3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          gap,
        ],
        Text(t.setupBecomeAdmin, style: AppTypography.small()),
        gap,
        HmsTextField(
          label: t.setupHospitalName,
          controller: _name,
          required: true,
        ),
        gap,
        HmsTextField(
          label: t.setupRegCode,
          controller: _code,
          hint: t.setupRegCodeHint,
        ),
        gap,
        Text(t.setupType, style: AppTypography.small()),
        const SizedBox(height: AppSpacing.x2),
        ChoiceWrap<String>(
          options: [
            ('Private', t.hospPrivate),
            ('Government', t.hospGovernment),
            ('Trust', t.setupTrust),
          ],
          selected: _type,
          onSelected: (type) => setState(() => _type = type),
        ),
        gap,
        HmsTextField(
          label: t.setupPhone,
          controller: _phone,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        gap,
        HmsTextField(
          label: t.usersEmail,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
        gap,
        HmsTextField(label: t.hospAddressLabel, controller: _address),
        gap,
        HmsTextField(label: t.setupCity, controller: _city),
        gap,
        HmsTextField(label: t.setupState, controller: _state),
        const SizedBox(height: AppSpacing.x4),
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            HmsButton(
              label: t.setupCreateHospital,
              icon: LucideIcons.plus,
              surface: HmsSurface.card,
              onPressed: _saving || _name.text.trim().isEmpty ? null : _submit,
            ),
            if (current != null)
              HmsButton(
                label: t.cancel,
                variant: HmsButtonVariant.ghost,
                surface: HmsSurface.card,
                onPressed: () => setState(() => _creating = false),
              ),
          ],
        ),
      ],
    );
  }
}

/// Names as small badges, or the empty sentence.
class _NameBadges extends StatelessWidget {
  const _NameBadges({required this.names, required this.empty});

  final List<String> names;
  final String empty;

  @override
  Widget build(BuildContext context) => names.isEmpty
      ? Text(empty, style: AppTypography.small())
      : Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final name in names)
              ToneBadge(label: name, tone: AlertTone.info),
          ],
        );
}

class _DepartmentsStep extends StatefulWidget {
  const _DepartmentsStep({
    required this.hospitalId,
    required this.departments,
    required this.onChange,
  });

  final int hospitalId;
  final List<Department> departments;
  final Future<void> Function() onChange;

  @override
  State<_DepartmentsStep> createState() => _DepartmentsStepState();
}

class _DepartmentsStepState extends State<_DepartmentsStep> {
  final _name = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final t = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppScope.read(context).hospital.saveDepartment(
        widget.hospitalId,
        DepartmentDraft(name: _name.text.trim()),
      );
      _name.clear();
      await widget.onChange();
    } catch (error) {
      if (mounted) {
        setState(() => _error = adminErrorMessage(t, error, t.setupDeptFailed));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
          label: t.setupDeptName,
          controller: _name,
          placeholder: t.setupDeptHint,
        ),
        const SizedBox(height: AppSpacing.x3),
        Align(
          alignment: Alignment.centerLeft,
          child: HmsButton(
            label: t.setupAdd,
            icon: LucideIcons.plus,
            surface: HmsSurface.card,
            onPressed: _saving || _name.text.trim().isEmpty ? null : _add,
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        _NameBadges(
          names: [for (final d in widget.departments) d.name],
          empty: t.setupNoDepts,
        ),
      ],
    );
  }
}

class _WardsStep extends StatefulWidget {
  const _WardsStep({
    required this.hospitalId,
    required this.wards,
    required this.onChange,
  });

  final int hospitalId;
  final List<Ward> wards;
  final Future<void> Function() onChange;

  @override
  State<_WardsStep> createState() => _WardsStepState();
}

class _WardsStepState extends State<_WardsStep> {
  WardCreated? _created;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final created = _created;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (created != null) ...[
          HmsAlert(
            tone: AlertTone.success,
            title: t.setupWardCreated(
              created.name,
              '${created.roomCount}',
              '${created.bedCount}',
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        _NameBadges(
          names: [for (final w in widget.wards) w.name],
          empty: t.setupNoWards,
        ),
        const SizedBox(height: AppSpacing.x4),
        WardBedsForm(
          onCreate: (draft) async {
            final ward = await AppScope.read(context).hospital
                .createWardWithBeds(widget.hospitalId, draft);
            if (mounted) setState(() => _created = ward);
            await widget.onChange();
          },
        ),
        const SizedBox(height: AppSpacing.x3),
        Text(t.setupBedsLater, style: AppTypography.caption()),
      ],
    );
  }
}
