import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../dashboard/role_homes.dart' show roleLabel;
import '../../operations/ops_ui.dart';
import '../data/admin_models.dart';
import 'admin_log_cards.dart' show Loaded, settle;

/// SecuritySettings.jsx: the hospital's sessions, sign-ins, permissions and
/// alerts for its Admin, and the server configuration for platform staff.
/// Read only; each part shows only when the server allows it.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen>
    with PullToRefresh<SecurityScreen> {
  late final _services = AppScope.read(context);
  Loaded<SecurityOverview>? _overview;
  Loaded<ServerSecurity>? _server;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Future<void> reload() async {
    final results = await Future.wait<Object>([
      settle(_services.admin.securityOverview),
      settle(_services.admin.serverSecurity),
    ]);
    if (!mounted) return;
    setState(() {
      _overview = results[0] as Loaded<SecurityOverview>;
      _server = results[1] as Loaded<ServerSecurity>;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final overview = _overview?.value;
    final server = _server?.value;
    final loading = _overview == null || _server == null;
    final error = _overview?.error;
    final bothFailed = !loading && overview == null && server == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.secTitle, description: t.secIntro),
        const SizedBox(height: AppSpacing.x4),
        if (bothFailed && error != null) ...[
          HmsAlert(
            tone: AlertTone.danger,
            title: error is ApiException && error.statusCode == 403
                ? t.secForbidden
                : apiErrorMessage(t, error),
          ),
          const SizedBox(height: AppSpacing.x4),
        ],
        if (loading)
          HmsLoading(label: t.loading)
        else if (bothFailed)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.shieldCheck,
              title: t.secUnavailable,
            ),
          )
        else ...[
          if (overview != null) _HospitalOverview(data: overview),
          if (server != null) _ServerSettings(data: server),
        ],
      ],
    );
  }
}

String _time(AppLocalizations t, DateTime? value) => value == null
    ? '—'
    : DateFormat.yMd(t.localeName).add_jm().format(value.toLocal());

/// One titled card of rows, or its empty sentence.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.empty,
    required this.rows,
  });

  final String title;
  final String empty;
  final List<(String, List<String>)> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x4),
    child: HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: title),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5,
                0,
                AppSpacing.x5,
                AppSpacing.x4,
              ),
              child: Text(empty, style: AppTypography.small()),
            )
          else
            HmsDividedColumn(
              children: [
                for (final (main, lines) in rows)
                  Padding(
                    padding: AppSpacing.cardRow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          main,
                          style: AppTypography.small(weight: FontWeight.w600),
                        ),
                        for (final line in lines)
                          if (line.isNotEmpty)
                            Text(line, style: AppTypography.caption()),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}

class _HospitalOverview extends StatelessWidget {
  const _HospitalOverview({required this.data});

  final SecurityOverview data;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final alerts = data.alerts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsAlert(
          tone: alerts.isEmpty ? AlertTone.success : AlertTone.warning,
          title: alerts.isEmpty
              ? t.secNoAlerts
              : t.secAlertCount('${alerts.length}'),
          message: data.requireVerifiedDoctors
              ? t.secVerifiedRequired
              : t.secUnverified('${data.unverifiedDoctors}'),
        ),
        const SizedBox(height: AppSpacing.x4),
        _Section(
          title: t.secAlerts,
          empty: t.secAlertsEmpty,
          rows: [
            for (final a in alerts) (a.detail, [a.name, _time(t, a.at)]),
          ],
        ),
        _Section(
          title: t.secSessions,
          empty: t.secSessionsEmpty,
          rows: [
            for (final s in data.sessions)
              (
                s.name,
                [
                  s.device,
                  t.secSignedInLast(_time(t, s.signedIn), _time(t, s.lastUsed)),
                ],
              ),
          ],
        ),
        _Section(
          title: t.secSignIns,
          empty: t.secSignInsEmpty,
          rows: [
            for (final s in data.signIns) (s.name, [s.action, _time(t, s.at)]),
          ],
        ),
        _Section(
          title: t.secStaff,
          empty: t.secStaffEmpty,
          rows: [
            for (final s in data.staff)
              (
                s.name,
                [
                  '${roleLabel(t, s.role)} · ${s.active ? t.usersActive : t.usersInactive}',
                  s.permissions.isEmpty ? '—' : s.permissions.join(', '),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _ServerSettings extends StatelessWidget {
  const _ServerSettings({required this.data});

  final ServerSecurity data;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final weak = data.settings.where((s) => s.secure == false).length;
    String value(Object? v) => v is bool ? (v ? t.secOn : t.secOff) : '$v';
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.secServer,
            description:
                '${weak > 0 ? t.secWeak('$weak') : t.secAllGood} ${data.howToChange}',
          ),
          HmsDividedColumn(
            children: [
              for (final s in data.settings)
                Padding(
                  padding: AppSpacing.cardRow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.label,
                              style: AppTypography.small(
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(value(s.value), style: AppTypography.small()),
                        ],
                      ),
                      if (s.note != null)
                        Text(s.note!, style: AppTypography.caption()),
                      Row(
                        children: [
                          Expanded(child: _Verdict(secure: s.secure)),
                          Text(
                            s.key,
                            style: AppTypography.caption(
                              color: AppColors.onCardMuted,
                            ),
                          ),
                        ],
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
}

/// Recommended / Not for production / Information, as the web shows it.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.secure});

  final bool? secure;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final (icon, label, color) = switch (secure) {
      true => (LucideIcons.circleCheck, t.secRecommended, AppColors.green500),
      false => (
        LucideIcons.circleAlert,
        t.secNotProduction,
        AppColors.amber500,
      ),
      null => (LucideIcons.info, t.secInformation, AppColors.onCardMuted),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: AppSpacing.x1),
        Text(label, style: AppTypography.caption(color: color)),
      ],
    );
  }
}
