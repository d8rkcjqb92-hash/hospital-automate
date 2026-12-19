import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/security/session_controller.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_search_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../admin/ui/department_widgets.dart';
import '../../admin/ui/hospital_list_section.dart';
import '../../admin/ui/staff_admin_widgets.dart';
import '../../emergency/data/emergency_models.dart' show DoctorOption;
import '../../dashboard/role_homes.dart' show roleLabel;
import '../../operations/ops_ui.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart' show DetailRow, RecordSection;
import '../data/hospital_models.dart';

/// Admin paths of these pages (nav_config.dart, as on the web).
abstract final class HospitalRoutes {
  static const hospitals = '/admin/hospitals';
  static const departments = '/admin/departments';
  static const staff = '/admin/users';
}

const _searchDelay = Duration(milliseconds: 350);

/// `/admin/hospitals`: the acting hospital's record, wards and the
/// hospitals this login may switch between. Switching re-scopes every
/// request (`X-Hospital-ID`); the server re-checks membership each time.
class HospitalOverviewScreen extends StatefulWidget {
  const HospitalOverviewScreen({super.key});

  @override
  State<HospitalOverviewScreen> createState() => _HospitalOverviewScreenState();
}

class _HospitalOverviewScreenState extends State<HospitalOverviewScreen>
    with PullToRefresh<HospitalOverviewScreen> {
  late final _services = AppScope.read(context);
  late final RecordLoader<HospitalInfo> _info = RecordLoader(
    () => _services.hospital.hospital(_services.session.activeHospitalId ?? 0),
  );
  late final RecordLoader<List<Ward>> _wards = RecordLoader(
    _services.hospital.wards,
  );
  final _list = GlobalKey<HospitalListSectionState>();

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _info.dispose();
    _wards.dispose();
    super.dispose();
  }

  @override
  Future<void> reload() => Future.wait([_info.load(), _wards.load()]);

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.of(context).session;
    String count(int? n) => n == null ? '—' : '$n';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navHospitals,
          description: t.hospIntro,
          actions: [
            HmsButton(
              label: t.hospListAdd,
              icon: LucideIcons.plus,
              onPressed: () => _list.currentState?.openForm(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        RecordSection<HospitalInfo>(
          loader: _info,
          builder: (context, h) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatTileGrid(
                children: [
                  StatTile(
                    label: t.hospDepartments,
                    value: count(h.departments),
                    icon: LucideIcons.clipboardList,
                  ),
                  StatTile(
                    label: t.hospDoctors,
                    value: count(h.doctors),
                    icon: LucideIcons.stethoscope,
                    tone: HmsTone.accent,
                  ),
                  StatTile(
                    label: t.hospNurses,
                    value: count(h.nurses),
                    icon: LucideIcons.heartPulse,
                    tone: HmsTone.success,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x4),
              HmsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HmsCardHeader(
                      title: h.name,
                      icon: LucideIcons.hospital,
                      trailing: ToneBadge(
                        label: h.isActive ? t.hospActive : t.hospInactive,
                        tone: h.isActive ? AlertTone.success : AlertTone.danger,
                      ),
                    ),
                    DetailRow(label: t.hospCode, value: h.code),
                    DetailRow(label: t.hospType, value: h.type),
                    DetailRow(label: t.hospAddress, value: h.fullAddress),
                    DetailRow(label: t.hospPhone, value: h.phone),
                    DetailRow(label: t.hospEmail, value: h.email),
                    DetailRow(
                      label: t.hospGrievanceOfficer,
                      value: [
                        ?h.grievanceOfficerName,
                        ?h.grievanceOfficerPhone,
                        ?h.grievanceOfficerEmail,
                      ].join(' · '),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        SectionHeading(title: t.hospWards),
        const SizedBox(height: AppSpacing.x2),
        RecordSection<List<Ward>>(
          loader: _wards,
          skeletons: 1,
          builder: (context, wards) => HmsCard(
            child: wards.isEmpty
                ? HmsEmptyState(
                    icon: LucideIcons.bedDouble,
                    title: t.hospNoWards,
                  )
                : HmsDividedColumn(
                    children: [
                      for (final ward in wards)
                        DetailRow(label: ward.name, value: ward.wardType),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        SectionHeading(title: t.hospYourHospitals),
        const SizedBox(height: AppSpacing.x2),
        HmsCard(
          child: HmsDividedColumn(
            children: [
              for (final hospital in session.state.hospitals)
                _HospitalChoice(
                  hospital: hospital,
                  current: hospital.id == session.activeHospitalId,
                  onSwitch: () => session.selectHospital(hospital.id),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x6),
        // Hospitals.jsx: the list with totals, filters and changes.
        HospitalListSection(key: _list),
      ],
    );
  }
}

class _HospitalChoice extends StatelessWidget {
  const _HospitalChoice({
    required this.hospital,
    required this.current,
    required this.onSwitch,
  });

  final HospitalContext hospital;
  final bool current;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      key: ValueKey('hospital-choice-${hospital.id}'),
      padding: AppSpacing.cardRow,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hospital.name,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                if (hospital.role != null)
                  Text(
                    t.actingAs(hospital.role!),
                    style: AppTypography.small(),
                  ),
              ],
            ),
          ),
          if (current)
            ToneBadge(label: t.hospCurrent, tone: AlertTone.success)
          else
            HmsButton(
              label: t.hospSwitch,
              surface: HmsSurface.card,
              variant: HmsButtonVariant.secondary,
              size: HmsButtonSize.small,
              onPressed: onSwitch,
            ),
        ],
      ),
    );
  }
}

/// `/admin/departments`: departments of the acting hospital (read-only here).
class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen>
    with PullToRefresh<DepartmentsScreen> {
  late final RecordLoader<List<Department>> _loader = RecordLoader(
    AppScope.read(context).hospital.departments,
  );

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _loader.dispose();
    super.dispose();
  }

  @override
  Future<void> reload() => _loader.load();

  // Departments.jsx additions: add, edit, status toggle, search, filter.
  String _search = '';
  StaffStatusFilter _status = StaffStatusFilter.all;
  String? _error;

  bool _matches(Department dept) {
    final text = _search.toLowerCase().trim();
    final searchOk =
        text.isEmpty ||
        [
          dept.name,
          ?dept.code,
          ?dept.headName,
        ].any((v) => v.toLowerCase().contains(text));
    final statusOk = switch (_status) {
      StaffStatusFilter.all => true,
      StaffStatusFilter.active => dept.isActive,
      StaffStatusFilter.inactive => !dept.isActive,
    };
    return searchOk && statusOk;
  }

  Future<void> _openForm([Department? editing]) async {
    final services = AppScope.read(context);
    final hospitalId = services.session.activeHospitalId;
    if (hospitalId == null) return;
    // The head list still opens empty if doctors cannot be read.
    final doctors = await services.hospital.departmentDoctors().catchError(
      (_) => const <DoctorOption>[],
    );
    if (!mounted) return;
    final saved = await showDepartmentForm(
      context,
      editing: editing,
      doctors: doctors,
      onSave: (draft) =>
          services.hospital.saveDepartment(hospitalId, draft, id: editing?.id),
    );
    if (saved) await _loader.load();
  }

  Future<void> _toggle(Department dept) async {
    final t = context.l10n;
    setState(() => _error = null);
    try {
      await AppScope.read(context).hospital
          .setDepartmentActive(dept.id, active: !dept.isActive);
      await _loader.load();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = adminErrorMessage(t, error, t.deptStatusFailed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = AppScope.of(context).session.state.activeHospital;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navDepartments,
          description: hospital == null
              ? t.deptIntro
              : t.deptIntroHospital(hospital.name),
          actions: [
            HmsButton(
              label: t.deptAdd,
              icon: LucideIcons.plus,
              onPressed: _openForm,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        ListenableBuilder(
          listenable: _loader,
          builder: (context, _) {
            final rows = _loader.data;
            if (rows == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x4),
              child: DepartmentTotals(departments: rows),
            );
          },
        ),
        HmsSearchField(
          hint: t.deptSearch,
          onChanged: (text) => setState(() => _search = text),
        ),
        const SizedBox(height: AppSpacing.x3),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterMenu<StaffStatusFilter>(
            value: _status,
            options: [
              (StaffStatusFilter.all, t.deptAllStatus),
              (StaffStatusFilter.active, t.usersActive),
              (StaffStatusFilter.inactive, t.usersInactive),
            ],
            onSelected: (status) => setState(() => _status = status),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        RecordSection<List<Department>>(
          loader: _loader,
          builder: (context, all) {
            final rows = all.where(_matches).toList();
            if (rows.isEmpty) {
              return HmsCard(
                child: HmsEmptyState(
                  icon: LucideIcons.clipboardList,
                  title: t.deptNone,
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final dept in rows) ...[
                  HmsCard(
                    key: ValueKey('dept-${dept.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HmsCardHeader(
                          title: dept.name,
                          description: dept.code,
                          // The web's status button: tap to turn on or off.
                          trailing: InkWell(
                            onTap: () => _toggle(dept),
                            child: ToneBadge(
                              label: dept.isActive
                                  ? t.hospActive
                                  : t.hospInactive,
                              tone: dept.isActive
                                  ? AlertTone.success
                                  : AlertTone.danger,
                            ),
                          ),
                        ),
                        DetailRow(label: t.deptHead, value: dept.headName),
                        DetailRow(
                          label: t.hospDoctors,
                          value: dept.doctors?.toString(),
                        ),
                        if (dept.description != null)
                          DetailRow(
                            label: t.deptDescription,
                            value: dept.description,
                          ),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.x4),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: HmsButton(
                              label: t.deptEdit,
                              icon: LucideIcons.pencil,
                              size: HmsButtonSize.small,
                              variant: HmsButtonVariant.secondary,
                              surface: HmsSurface.card,
                              onPressed: () => _openForm(dept),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// `/admin/users`: staff of the acting hospital, for its Admin or Manager.
/// Other roles get the server's 403, shown as a plain explanation.
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen>
    with PullToRefresh<StaffScreen> {
  late final _repository = AppScope.read(context).hospital;
  late final RecordLoader<List<StaffMember>> _staff = RecordLoader(
    () => _repository.staff(search: _search),
  );
  late final RecordLoader<List<Department>> _departments = RecordLoader(
    _repository.departments,
  );
  String _search = '';
  Timer? _debounce;

  // Users.jsx additions: invite, filters, per-person changes.
  bool _showInvite = false;
  String? _roleFilter;
  StaffStatusFilter _statusFilter = StaffStatusFilter.all;
  String? _notice;
  String? _error;
  InviteResult? _link;
  int? _busyId;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _staff.dispose();
    _departments.dispose();
    super.dispose();
  }

  bool _matchesFilters(StaffMember member) {
    final roleOk = _roleFilter == null || member.role == _roleFilter;
    final statusOk = switch (_statusFilter) {
      StaffStatusFilter.all => true,
      StaffStatusFilter.active => member.membershipActive,
      StaffStatusFilter.inactive => !member.membershipActive,
    };
    return roleOk && statusOk;
  }

  /// Runs one change, then shows [success] (or the server's reason) and
  /// reloads the list, as the web's `run` does.
  Future<void> _run(
    StaffMember member,
    Future<void> Function() change,
    String Function() success,
  ) async {
    final t = context.l10n;
    setState(() {
      _busyId = member.userId;
      _notice = null;
      _error = null;
    });
    try {
      await change();
      if (mounted) setState(() => _notice = success());
      await _staff.load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = adminErrorMessage(t, error, t.usersNotSaved));
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _manage(StaffMember member, List<Department> departments) async {
    final t = context.l10n;
    final action = await showStaffManageSheet(
      context,
      member: member,
      departments: departments,
    );
    if (action == null || !mounted) return;
    switch (action) {
      case ChangeRole(:final role):
        await _run(
          member,
          () => _repository.setRole(member.userId, role),
          () => t.usersRoleChanged(member.name, roleLabel(t, role)),
        );
      case ChangeDepartment(:final departmentId):
        final name = departments
            .where((d) => d.id == departmentId)
            .firstOrNull
            ?.name;
        await _run(
          member,
          () => _repository.setDepartment(member.userId, departmentId),
          () => name == null
              ? t.usersAllDeptChanged(member.name)
              : t.usersDeptChanged(member.name, name),
        );
      case ToggleAccess():
        final restore = !member.membershipActive;
        if (!restore &&
            !await showHmsConfirm(
              context,
              title: t.usersRemoveAccess,
              message: t.usersRemoveConfirm(member.name),
              confirmLabel: t.usersRemoveAccess,
              destructive: true,
            )) {
          return;
        }
        await _run(
          member,
          () => _repository.setAccess(member.userId, active: restore),
          () => restore
              ? t.usersRestored(member.name)
              : t.usersRemoved(member.name),
        );
      case ResendInvite():
        await _run(member, () async {
          final link = await _repository.resendInvite(member.userId);
          if (mounted) setState(() => _link = link);
        }, () => t.usersNewLinkNotice(member.name));
    }
  }

  Future<InviteResult> _invite(StaffInvite invite) async {
    final result = await _repository.inviteStaff(invite);
    await _staff.load();
    return result;
  }

  @override
  Future<void> reload() => Future.wait([_staff.load(), _departments.load()]);

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(_searchDelay, () {
      _search = text;
      _staff.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navUsers,
          description: t.staffIntro,
          actions: [
            HmsButton(
              label: t.usersInvite,
              icon: LucideIcons.userPlus,
              onPressed: () => setState(() => _showInvite = !_showInvite),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x3),
        ],
        if (_notice != null && _error == null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x3),
        ],
        if (_link != null) ...[
          InviteLinkCard(key: ObjectKey(_link), result: _link!),
          const SizedBox(height: AppSpacing.x3),
        ],
        if (_showInvite) ...[
          ListenableBuilder(
            listenable: _departments,
            builder: (context, _) => InviteStaffCard(
              departments: _departments.data ?? const [],
              onInvite: _invite,
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
        ],
        ListenableBuilder(
          listenable: _staff,
          builder: (context, _) {
            final rows = _staff.data;
            if (rows == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x4),
              child: StaffTotals(staff: rows),
            );
          },
        ),
        HmsSearchField(hint: t.staffSearch, onChanged: _onSearch),
        const SizedBox(height: AppSpacing.x3),
        StaffFilters(
          role: _roleFilter,
          status: _statusFilter,
          onRole: (role) => setState(() => _roleFilter = role),
          onStatus: (status) => setState(() => _statusFilter = status),
        ),
        const SizedBox(height: AppSpacing.x4),
        ListenableBuilder(
          listenable: Listenable.merge([_staff, _departments]),
          builder: (context, _) {
            final error = _staff.error;
            if (error is ApiException && error.kind == ApiErrorKind.forbidden) {
              return HmsCard(
                child: HmsEmptyState(
                  icon: LucideIcons.lock,
                  title: t.staffManagersOnly,
                ),
              );
            }
            final departments = _departments.data ?? const <Department>[];
            final names = {for (final d in departments) d.id: d.name};
            return RecordSection<List<StaffMember>>(
              loader: _staff,
              builder: (context, all) {
                final rows = all.where(_matchesFilters).toList();
                if (rows.isEmpty) {
                  return HmsCard(
                    child: HmsEmptyState(
                      icon: LucideIcons.users,
                      title: t.staffNone,
                    ),
                  );
                }
                return HmsCard(
                  child: HmsDividedColumn(
                    children: [
                      for (final member in rows)
                        _StaffRow(
                          member: member,
                          department: names[member.departmentId],
                          busy: _busyId == member.userId,
                          onManage: () => _manage(member, departments),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _StaffRow extends StatelessWidget {
  const _StaffRow({
    required this.member,
    this.department,
    this.busy = false,
    this.onManage,
  });

  final StaffMember member;
  final String? department;

  /// A change for this person is being saved.
  final bool busy;

  /// Opens the role / department / access sheet (Users.jsx row controls).
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final (label, tone) = member.invitePending
        ? (t.staffInvitePending, AlertTone.warning)
        : member.membershipActive
        ? (t.hospActive, AlertTone.success)
        : (t.staffAccessEnded, AlertTone.danger);
    return Padding(
      key: ValueKey('staff-${member.userId}'),
      padding: AppSpacing.cardRow,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
                Text(
                  [?member.role, ?department, ?member.employeeId].join(' · '),
                  style: AppTypography.small(),
                ),
                if (member.username != null ||
                    member.email != null ||
                    member.phone != null)
                  Text(
                    [
                      ?member.username,
                      ?member.email,
                      ?member.phone,
                    ].join(' · '),
                    style: AppTypography.caption(),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ToneBadge(label: label, tone: tone),
              if (onManage != null) ...[
                const SizedBox(height: AppSpacing.x2),
                HmsButton(
                  label: t.usersManage,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: busy ? null : onManage,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
