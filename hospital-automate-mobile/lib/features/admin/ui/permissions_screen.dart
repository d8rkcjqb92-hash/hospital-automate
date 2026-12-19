import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
import '../data/admin_models.dart';
import '../data/role_catalog.dart';
import 'staff_admin_widgets.dart' show adminErrorMessage;

/// Permissions.jsx: what each built-in role can see and do. An Admin can
/// narrow a module for a role at this hospital (view only / no access),
/// never widen it; everyone else reads it. The server enforces the rules.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with PullToRefresh<PermissionsScreen> {
  late final _services = AppScope.read(context);
  late String _selected = _initialRole();
  List<RoleRestriction> _restrictions = const [];
  String? _notice;
  String? _error;
  String? _saving;

  String _initialRole() {
    final active = _services.session.state.activeRole;
    return builtInStaffRoles.any((r) => r.name == active)
        ? active!
        : builtInStaffRoles.first.name;
  }

  int? get _hospitalId => _services.session.activeHospitalId;

  bool get _canRestrict =>
      _services.session.state.activeRole == 'Admin' && _hospitalId != null;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Future<void> reload() async {
    final hospitalId = _hospitalId;
    if (hospitalId == null) return;
    try {
      final rules = await _services.admin.roleRestrictions(hospitalId);
      if (mounted) setState(() => _restrictions = rules);
    } catch (_) {
      // Without the rules the built-in access is shown, as on the web.
    }
  }

  RoleRestriction? _ruleFor(String role, String module) => _restrictions
      .where((r) => r.role == role && r.module == module)
      .firstOrNull;

  bool _allowed(BuiltInRole role, String module, String action) {
    final rule = _ruleFor(role.name, module);
    if (rule?.access == 'none') return false;
    if (rule?.access == 'view' && action != 'View') return false;
    return role.grants(module, action);
  }

  Future<void> _change(String role, String module, String next) async {
    final t = context.l10n;
    final hospitalId = _hospitalId;
    if (hospitalId == null) return;
    final rule = _ruleFor(role, module);
    if ((rule?.access ?? 'full') == next) return;
    setState(() {
      _saving = module;
      _notice = null;
      _error = null;
    });
    final admin = _services.admin;
    try {
      if (next == 'full') {
        await admin.removeRestriction(hospitalId, rule!.id);
      } else if (rule != null) {
        await admin.updateRestriction(hospitalId, rule.id, access: next);
      } else {
        await admin.createRestriction(
          hospitalId,
          role: role,
          module: module,
          access: next,
        );
      }
      await reload();
      if (mounted) setState(() => _notice = t.permSaved(role, module));
    } catch (error) {
      if (mounted) {
        setState(() => _error = adminErrorMessage(t, error, t.permSaveFailed));
      }
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final role = builtInStaffRoles.firstWhere((r) => r.name == _selected);
    final modules = [
      for (final m in allModules)
        if (permissionActions.any((a) => role.grants(m, a))) m,
    ];
    final editColumn = _canRestrict && !role.isAdmin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.navPermissions, description: t.permIntro),
        const SizedBox(height: AppSpacing.x4),
        HmsAlert(
          title: t.permBuiltInTitle,
          message: _canRestrict ? t.permBuiltInAdmin : t.permBuiltInReadOnly,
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
        HmsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RoleTabs(
                selected: _selected,
                onSelected: (name) => setState(() => _selected = name),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x5,
                  0,
                  AppSpacing.x5,
                  AppSpacing.x3,
                ),
                child: Text(role.description(t), style: AppTypography.small()),
              ),
              _HeaderRow(editColumn: editColumn),
              HmsDividedColumn(
                children: [
                  for (final module in modules)
                    _ModuleRow(
                      key: ValueKey('perm-$module'),
                      module: module,
                      allowed: (action) => _allowed(role, module, action),
                      trailing: !editColumn
                          ? null
                          : restrictableModules.contains(module)
                          ? _RestrictionMenu(
                              value:
                                  _ruleFor(role.name, module)?.access ?? 'full',
                              enabled: _saving == null,
                              onSelected: (next) =>
                                  _change(role.name, module, next),
                            )
                          : Text(t.permBuiltIn, style: AppTypography.caption()),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Text(
                  role.isAdmin
                      ? t.permAdminFull
                      : t.permNotListed(roleLabel(t, role.name)),
                  style: AppTypography.caption(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The web's role tabs, scrolling sideways.
class _RoleTabs extends StatelessWidget {
  const _RoleTabs({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(AppSpacing.x4),
      child: Row(
        children: [
          for (final role in builtInStaffRoles) ...[
            ChoiceChip(
              label: Text(roleLabel(t, role.name)),
              selected: role.name == selected,
              showCheckmark: false,
              backgroundColor: AppColors.cardButton,
              selectedColor: AppColors.brand400,
              side: const BorderSide(color: AppColors.onCardLineStrong),
              labelStyle: AppTypography.small(color: AppColors.onCard),
              onSelected: (_) => onSelected(role.name),
            ),
            const SizedBox(width: AppSpacing.x2),
          ],
        ],
      ),
    );
  }
}

const _actionWidth = 34.0;
const _trailingWidth = 100.0;

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.editColumn});

  final bool editColumn;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x2,
      ),
      child: Row(
        children: [
          Expanded(child: Text(t.rolesModule, style: AppTypography.caption())),
          for (final action in permissionActions)
            SizedBox(
              width: _actionWidth,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  action,
                  maxLines: 1,
                  style: AppTypography.caption(),
                ),
              ),
            ),
          if (editColumn)
            SizedBox(
              width: _trailingWidth,
              child: Text(
                t.permAtHospital,
                textAlign: TextAlign.end,
                style: AppTypography.caption(),
              ),
            ),
        ],
      ),
    );
  }
}

/// One module: a tick or a dash per action, then the hospital setting.
class _ModuleRow extends StatelessWidget {
  const _ModuleRow({
    super.key,
    required this.module,
    required this.allowed,
    this.trailing,
  });

  final String module;
  final bool Function(String action) allowed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      child: Row(
        children: [
          // One line, shrunk if needed: names never break mid-word.
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                module,
                maxLines: 1,
                style: AppTypography.small(weight: FontWeight.w600),
              ),
            ),
          ),
          for (final action in permissionActions)
            SizedBox(
              width: _actionWidth,
              child: allowed(action)
                  ? Icon(
                      LucideIcons.check,
                      size: 16,
                      color: AppColors.green500,
                      semanticLabel: t.permAllowed,
                    )
                  : Icon(
                      LucideIcons.minus,
                      size: 16,
                      color: AppColors.onCardMuted,
                      semanticLabel: t.permNotAllowed,
                    ),
            ),
          if (trailing != null)
            SizedBox(
              width: _trailingWidth,
              child: Align(alignment: Alignment.centerRight, child: trailing),
            ),
        ],
      ),
    );
  }
}

/// RoleRestrictionSelect: Built-in, View only or No access.
class _RestrictionMenu extends StatelessWidget {
  const _RestrictionMenu({
    required this.value,
    required this.enabled,
    required this.onSelected,
  });

  final String value;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final options = [
      ('full', t.permBuiltIn),
      ('view', t.permViewOnly),
      ('none', t.permNoAccess),
    ];
    final label = options.firstWhere((o) => o.$1 == value).$2;
    return PopupMenuButton<String>(
      enabled: enabled,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final (option, text) in options)
          PopupMenuItem(value: option, child: Text(text)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x2,
          vertical: AppSpacing.x1,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(color: AppColors.ink900),
              ),
            ),
            const Icon(
              LucideIcons.chevronDown,
              size: 14,
              color: AppColors.ink500,
            ),
          ],
        ),
      ),
    );
  }
}
