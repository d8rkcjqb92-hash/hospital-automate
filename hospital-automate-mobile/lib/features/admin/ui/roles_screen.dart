import 'package:material_ui/material_ui.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../dashboard/role_homes.dart' show roleLabel;
import '../../operations/ops_ui.dart';
import '../data/role_catalog.dart';

/// Roles.jsx: each built-in role, what it is for and how many active staff
/// hold it here, then the read-only access matrix. Roles are fixed in the
/// backend; people get roles on the Users page.
class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen>
    with PullToRefresh<RolesScreen> {
  late final _services = AppScope.read(context);
  Map<String, int> _counts = const {};
  bool _countsFailed = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Future<void> reload() async {
    try {
      final staff = await _services.hospital.staff();
      final counts = <String, int>{};
      for (final member in staff) {
        final role = member.role;
        if (member.membershipActive && role != null) {
          counts[role] = (counts[role] ?? 0) + 1;
        }
      }
      if (mounted) {
        setState(() {
          _counts = counts;
          _countsFailed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _countsFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.navRoles, description: t.rolesIntro),
        const SizedBox(height: AppSpacing.x4),
        if (_countsFailed) ...[
          HmsAlert(tone: AlertTone.warning, title: t.rolesCountsFailed),
          const SizedBox(height: AppSpacing.x4),
        ],
        for (final (role, description) in roleCards) ...[
          HmsCard(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        roleLabel(t, role),
                        style: AppTypography.cardTitle(),
                      ),
                    ),
                    ToneBadge(
                      label: t.rolesActive('${_counts[role] ?? 0}'),
                      tone: AlertTone.info,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(description(t), style: AppTypography.small()),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
        ],
        const SizedBox(height: AppSpacing.x3),
        const _AccessMatrixCard(),
      ],
    );
  }
}

/// The read-only matrix, scrolling sideways on a phone like the web table.
class _AccessMatrixCard extends StatelessWidget {
  const _AccessMatrixCard();

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final roles = [for (final (role, _) in roleCards) role];
    Widget cell(Widget child, {bool header = false}) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x2,
        vertical: AppSpacing.x2,
      ),
      child: header ? child : Center(child: child),
    );
    Widget access(String? value) => value == null
        ? Text('—', style: AppTypography.caption(color: AppColors.onCardMuted))
        : ToneBadge(
            label: value,
            tone: value == 'RW' ? AlertTone.success : AlertTone.info,
          );
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.rolesMatrix, description: t.rolesMatrixHint),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x3,
              0,
              AppSpacing.x3,
              AppSpacing.x4,
            ),
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              border: const TableBorder(
                horizontalInside: BorderSide(color: AppColors.onCardLine),
              ),
              children: [
                TableRow(
                  children: [
                    cell(
                      Text(t.rolesModule, style: AppTypography.caption()),
                      header: true,
                    ),
                    for (final role in roles)
                      cell(
                        Text(
                          roleLabel(t, role),
                          style: AppTypography.caption(),
                        ),
                      ),
                  ],
                ),
                for (final (module, rights) in accessMatrix)
                  TableRow(
                    children: [
                      cell(
                        Text(
                          module,
                          style: AppTypography.small(weight: FontWeight.w500),
                        ),
                        header: true,
                      ),
                      for (final role in roles) cell(access(rights[role])),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
