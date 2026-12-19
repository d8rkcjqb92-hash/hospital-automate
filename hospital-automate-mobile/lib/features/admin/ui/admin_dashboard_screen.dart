import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../dashboard/dashboard_stats.dart';
import '../../hospital/data/hospital_models.dart';
import '../../operations/ops_ui.dart';
import '../data/admin_models.dart';
import '../data/audit_text.dart';
import 'admin_log_cards.dart';

/// Admin paths (nav_config.dart, as on the web).
abstract final class AdminRoutes {
  static const dashboard = '/admin';
  static const audit = '/admin/audit';
  static const roles = '/admin/roles';
  static const permissions = '/admin/permissions';
  static const nurseDuty = '/admin/nurse-duty';
  static const security = '/admin/security';
  static const setup = '/admin/setup';
  static const emergencyAccess = '/emergency-access';
}

/// One tile of "Administration areas", shown when the role may view [module].
typedef _Area = ({
  String path,
  IconData icon,
  String Function(AppLocalizations) title,
  String Function(AppLocalizations) text,
  String module,
});

final List<_Area> _areas = [
  (
    path: '/admin/setup',
    icon: LucideIcons.hospital,
    title: (t) => t.adminAreaSetup,
    text: (t) => t.adminAreaSetupText,
    module: 'Users',
  ),
  (
    path: '/admin/users',
    icon: LucideIcons.users,
    title: (t) => t.navUsers,
    text: (t) => t.adminAreaUsersText,
    module: 'Users',
  ),
  (
    path: '/admin/roles',
    icon: LucideIcons.shieldCheck,
    title: (t) => t.navRoles,
    text: (t) => t.adminAreaRolesText,
    module: 'Roles',
  ),
  (
    path: '/admin/permissions',
    icon: LucideIcons.keyRound,
    title: (t) => t.navPermissions,
    text: (t) => t.adminAreaPermissionsText,
    module: 'Permissions',
  ),
  (
    path: '/admin/departments',
    icon: LucideIcons.clipboardList,
    title: (t) => t.navDepartments,
    text: (t) => t.adminAreaDepartmentsText,
    module: 'Departments',
  ),
  (
    path: '/admin/hospitals',
    icon: LucideIcons.building,
    title: (t) => t.navHospitals,
    text: (t) => t.adminAreaHospitalsText,
    module: 'Hospitals',
  ),
  (
    path: '/doctors',
    icon: LucideIcons.stethoscope,
    title: (t) => t.navDoctors,
    text: (t) => t.adminAreaDoctorsText,
    module: 'Doctors',
  ),
  (
    path: '/nurses',
    icon: LucideIcons.userCog,
    title: (t) => t.adminAreaNursing,
    text: (t) => t.adminAreaNursingText,
    module: 'Nurses',
  ),
  (
    path: '/compounter',
    icon: LucideIcons.userCog,
    title: (t) => t.adminAreaCompounders,
    text: (t) => t.adminAreaCompoundersText,
    module: 'Compounders',
  ),
];

/// Everything the page shows, each part loaded on its own (allSettled).
class _AdminData {
  const _AdminData({
    required this.staff,
    required this.departments,
    required this.stats,
    required this.audit,
    required this.deliveries,
    required this.voiceCalls,
    required this.rights,
  });

  final Loaded<List<StaffMember>> staff;
  final Loaded<List<Department>> departments;
  final Loaded<DashboardStats> stats;
  final Loaded<List<AuditEntry>> audit;
  final Loaded<List<MessageDelivery>> deliveries;
  final Loaded<List<VoiceCall>> voiceCalls;
  final Loaded<List<RightsRequest>> rights;
}

/// AdminDashboard.jsx: staff figures, the administration areas this role
/// may open, recent audit activity, message and voice-call logs and open
/// patient data requests. The server checks every request.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with PullToRefresh<AdminDashboardScreen> {
  late final _services = AppScope.read(context);
  _AdminData? _data;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Future<void> reload() async {
    final hospitalId = _services.session.activeHospitalId;
    if (hospitalId == null) return;
    setState(() => _loading = true);
    final admin = _services.admin;
    final results = await Future.wait<Object>([
      settle(() => _services.hospital.staff()),
      settle(_services.hospital.departments),
      settle(() => _services.dashboard.fetch(hospitalId)),
      settle(() => admin.recentAudit(hospitalId)),
      settle(() => admin.deliveries(hospitalId)),
      settle(() => admin.voiceCalls(hospitalId)),
      settle(admin.openRightsRequests),
    ]);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _data = _AdminData(
        staff: results[0] as Loaded<List<StaffMember>>,
        departments: results[1] as Loaded<List<Department>>,
        stats: results[2] as Loaded<DashboardStats>,
        audit: results[3] as Loaded<List<AuditEntry>>,
        deliveries: results[4] as Loaded<List<MessageDelivery>>,
        voiceCalls: results[5] as Loaded<List<VoiceCall>>,
        rights: results[6] as Loaded<List<RightsRequest>>,
      );
    });
  }

  Future<void> _answer(
    RightsRequest row,
    RightsOutcome outcome,
    String response,
  ) async {
    await _services.admin.respondToRightsRequest(row.id, outcome, response);
    final rights = await settle(_services.admin.openRightsRequests);
    final data = _data;
    if (!mounted || data == null) return;
    setState(
      () => _data = _AdminData(
        staff: data.staff,
        departments: data.departments,
        stats: data.stats,
        audit: data.audit,
        deliveries: data.deliveries,
        voiceCalls: data.voiceCalls,
        rights: rights,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final session = AppScope.of(context).session;
    final hospital = session.state.activeHospital;
    final data = _data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.groupAdministration,
          description: hospital == null
              ? t.adminSelectHospital
              : t.adminIntro(hospital.name),
          actions: [
            if (hospital != null)
              HmsButton(
                label: t.refresh,
                icon: LucideIcons.refreshCw,
                variant: HmsButtonVariant.secondary,
                onPressed: _loading ? null : reload,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (hospital == null)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.hospital,
              title: t.adminSelectHospitalTitle,
              description: t.adminSelectHospitalBody,
            ),
          )
        else ...[
          if (data != null && _failedFigures(data))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x4),
              child: HmsAlert(
                tone: AlertTone.warning,
                title: t.adminSomeFigures,
              ),
            ),
          _Tiles(data: data),
          const SizedBox(height: AppSpacing.x5),
          _AreasCard(canView: session.state.canView),
          const SizedBox(height: AppSpacing.x5),
          _ActivityCard(audit: data?.audit),
          const SizedBox(height: AppSpacing.x5),
          DeliveryLogCard(data: data?.deliveries),
          const SizedBox(height: AppSpacing.x5),
          VoiceCallLogCard(data: data?.voiceCalls),
          const SizedBox(height: AppSpacing.x5),
          RightsRequestsCard(data: data?.rights, onAnswer: _answer),
        ],
      ],
    );
  }

  /// The web warns only for staff, departments and figures.
  bool _failedFigures(_AdminData data) =>
      data.staff.error != null ||
      data.departments.error != null ||
      data.stats.error != null;
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.data});

  final _AdminData? data;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final number = NumberFormat.decimalPattern('en_IN');
    String? show(int? value) => value == null ? null : number.format(value);
    final staff = data?.staff.value;
    final stats = data?.stats.value;
    return StatTileGrid(
      children: [
        StatTile(
          label: t.adminActiveStaff,
          value: show(staff?.where((s) => s.membershipActive).length),
          icon: LucideIcons.usersRound,
          hint: staff == null ? null : t.adminInTotal('${staff.length}'),
        ),
        StatTile(
          label: t.adminInvitePending,
          value: show(staff?.where((s) => s.invitePending).length),
          icon: LucideIcons.userCheck,
          tone: HmsTone.warning,
          hint: t.adminInviteHint,
        ),
        StatTile(
          label: t.navDepartments,
          value: show(data?.departments.value?.length),
          icon: LucideIcons.clipboardList,
          tone: HmsTone.accent,
        ),
        StatTile(
          label: t.navDoctors,
          value: show(stats?.count('doctors', 'total')),
          icon: LucideIcons.stethoscope,
          tone: HmsTone.success,
          hint: stats == null
              ? null
              : t.adminPatientsRegistered(
                  number.format(stats.count('patients', 'total')),
                ),
        ),
      ],
    );
  }
}

class _AreasCard extends StatelessWidget {
  const _AreasCard({required this.canView});

  final bool Function(String? module) canView;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.adminAreas),
          HmsDividedColumn(
            children: [
              for (final area in _areas)
                if (canView(area.module))
                  InkWell(
                    onTap: () => context.go(area.path),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.x5,
                        vertical: AppSpacing.x4,
                      ),
                      child: Row(
                        children: [
                          HmsIconTile(
                            icon: area.icon,
                            fill: AppColors.cardTintBrand,
                            size: 36,
                            iconSize: 18,
                          ),
                          const SizedBox(width: AppSpacing.x3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  area.title(t),
                                  style: AppTypography.small(
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  area.text(t),
                                  style: AppTypography.caption(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: AppColors.onCardMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "5 min ago" / "3 h ago" / the date (utils/activityText.js timeAgo).
String timeAgo(AppLocalizations t, DateTime? value, {DateTime? now}) {
  if (value == null) return '';
  final minutes = (now ?? DateTime.now()).difference(value).inSeconds / 60;
  final mins = minutes.round();
  if (mins < 1) return t.adminJustNow;
  if (mins < 60) return t.adminMinutesAgo('$mins');
  final hours = (mins / 60).round();
  if (hours < 24) return t.adminHoursAgo('$hours');
  return DateFormat.yMd(t.localeName).format(value.toLocal());
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.audit});

  final Loaded<List<AuditEntry>>? audit;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final loaded = audit;
    final rows = loaded?.value;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.adminRecentActivity,
            description: t.adminFromAudit,
            icon: LucideIcons.history,
            trailing: rows == null
                ? null
                : HmsButton(
                    label: t.adminOpenAudit,
                    size: HmsButtonSize.small,
                    variant: HmsButtonVariant.ghost,
                    surface: HmsSurface.card,
                    onPressed: () => context.go(AdminRoutes.audit),
                  ),
          ),
          if (loaded == null)
            HmsLoading(label: t.loading)
          else if (rows == null)
            HmsEmptyState(
              compact: true,
              icon: LucideIcons.history,
              title: t.adminAuditUnavailable,
              description: t.adminAuditUnavailableBody,
            )
          else if (rows.isEmpty)
            HmsEmptyState(
              compact: true,
              icon: LucideIcons.history,
              title: t.adminNoActivity,
            )
          else
            HmsDividedColumn(
              children: [
                for (final entry in rows.take(10))
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x5,
                      vertical: AppSpacing.x3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          describeAction(entry.action),
                          style: AppTypography.small(weight: FontWeight.w500),
                        ),
                        Text(
                          _activityLine(t, entry),
                          style: AppTypography.caption(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// "patient #12 · desk.test · 5 min ago", as the web writes it.
  static String _activityLine(AppLocalizations t, AuditEntry entry) {
    final record = [
      entry.modelName ?? '',
      if (entry.objectId != null && entry.objectId!.isNotEmpty)
        '#${entry.objectId}',
    ].where((s) => s.isNotEmpty).join(' ');
    final who =
        entry.username ??
        (entry.userId == null ? null : t.adminUserId('${entry.userId}'));
    return [
      record,
      ?who,
      timeAgo(t, entry.createdAt),
    ].where((s) => s.isNotEmpty).join(' · ');
  }
}
