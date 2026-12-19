import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../dashboard/role_homes.dart' show roleLabel;
import '../../hospital/data/hospital_models.dart';

/// What went wrong with an admin change, as the web shows it: the server's
/// own sentence (for example "Only an Admin can grant the Admin role."),
/// else the first field error, else the usual message.
String adminErrorMessage(AppLocalizations t, Object error, String fallback) {
  if (error is ApiException) {
    final server = error.serverMessage;
    if (server != null && server.trim().isNotEmpty) return server;
    final field = error.fieldErrors.values.expand((m) => m).firstOrNull;
    if (field != null) return field;
    if (error.kind == ApiErrorKind.network ||
        error.kind == ApiErrorKind.timeout) {
      return apiErrorMessage(t, error);
    }
  }
  return fallback;
}

/// Status filter of the Users page.
enum StaffStatusFilter { all, active, inactive }

/// The three counters above the list (Total staff, Active, Invite pending).
class StaffTotals extends StatelessWidget {
  const StaffTotals({super.key, required this.staff});

  final List<StaffMember> staff;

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
    return Row(
      children: [
        box(t.usersTotal, staff.length, AppColors.onCard),
        const SizedBox(width: AppSpacing.x3),
        box(
          t.usersActive,
          staff.where((m) => m.membershipActive).length,
          AppColors.green500,
        ),
        const SizedBox(width: AppSpacing.x3),
        box(
          t.usersInvitePendingTotal,
          staff.where((m) => m.invitePending).length,
          AppColors.amber500,
        ),
      ],
    );
  }
}

/// A menu button that shows the current choice (the web's <select>).
class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.value,
    required this.options,
    required this.onSelected,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final label = options.firstWhere((o) => o.$1 == value).$2;
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final (option, text) in options)
          PopupMenuItem(value: option, child: Text(text)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x3,
          vertical: AppSpacing.x2,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          border: Border.all(color: AppColors.lineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Shrinks with "…" at large text sizes instead of overflowing.
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.small(color: AppColors.ink900),
              ),
            ),
            const SizedBox(width: AppSpacing.x1),
            const Icon(
              LucideIcons.chevronDown,
              size: 16,
              color: AppColors.ink500,
            ),
          ],
        ),
      ),
    );
  }
}

/// Role and status filters (the web's two selects next to the search).
class StaffFilters extends StatelessWidget {
  const StaffFilters({
    super.key,
    required this.role,
    required this.status,
    required this.onRole,
    required this.onStatus,
  });

  /// Null means all roles.
  final String? role;
  final StaffStatusFilter status;
  final ValueChanged<String?> onRole;
  final ValueChanged<StaffStatusFilter> onStatus;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Wrap(
      spacing: AppSpacing.x2,
      runSpacing: AppSpacing.x2,
      children: [
        // A menu treats a null choice as "closed", so "All roles" is ''.
        FilterMenu<String>(
          value: role ?? '',
          options: [
            ('', t.usersAllRoles),
            for (final r in staffRoles) (r, roleLabel(t, r)),
          ],
          onSelected: (value) => onRole(value.isEmpty ? null : value),
        ),
        FilterMenu<StaffStatusFilter>(
          value: status,
          options: [
            (StaffStatusFilter.all, t.usersAllStatus),
            (StaffStatusFilter.active, t.usersActive),
            (StaffStatusFilter.inactive, t.usersInactive),
          ],
          onSelected: onStatus,
        ),
      ],
    );
  }
}

/// InviteLink: the one-time link for someone who still has to set a
/// password, with a copy button.
class InviteLinkCard extends StatefulWidget {
  const InviteLinkCard({super.key, required this.result});

  final InviteResult result;

  @override
  State<InviteLinkCard> createState() => _InviteLinkCardState();
}

class _InviteLinkCardState extends State<InviteLinkCard> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final result = widget.result;
    final url = result.inviteUrl;
    if (!result.invited || url == null) {
      return HmsAlert(
        tone: AlertTone.success,
        title: t.usersAlreadyStaff(
          result.member.name,
          roleLabel(t, result.member.role ?? ''),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HmsAlert(
          tone: AlertTone.success,
          title: t.usersInviteFor(result.member.name),
          message: [
            t.usersInviteUsername(result.username ?? ''),
            result.emailed ? t.usersEmailed : t.usersNotEmailed,
            t.usersLinkOnce,
          ].join(' '),
        ),
        const SizedBox(height: AppSpacing.x2),
        Container(
          padding: const EdgeInsets.all(AppSpacing.x3),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            border: Border.all(color: AppColors.lineStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                url,
                style: AppTypography.caption(color: AppColors.ink900),
              ),
              const SizedBox(height: AppSpacing.x2),
              HmsButton(
                label: _copied ? t.usersCopied : t.usersCopyLink,
                icon: _copied ? LucideIcons.check : LucideIcons.copy,
                size: HmsButtonSize.small,
                variant: HmsButtonVariant.secondary,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: url));
                  if (mounted) setState(() => _copied = true);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// InviteStaffForm.jsx: name, mobile, email, role, speciality (doctors) and
/// department. [onInvite] sends it; the card shows the result or the error.
class InviteStaffCard extends StatefulWidget {
  const InviteStaffCard({
    super.key,
    required this.departments,
    required this.onInvite,
  });

  final List<Department> departments;
  final Future<InviteResult> Function(StaffInvite invite) onInvite;

  @override
  State<InviteStaffCard> createState() => _InviteStaffCardState();
}

class _InviteStaffCardState extends State<InviteStaffCard> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _speciality = TextEditingController();
  String _role = 'Doctor';
  int? _department;
  bool _saving = false;
  String? _error;
  InviteResult? _result;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _speciality]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final t = context.l10n;
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (_name.text.trim().isEmpty) {
      setState(() => _error = t.usersNameRequired);
      return;
    }
    if (phone.length != 10) {
      setState(() => _error = t.usersPhoneInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _result = null;
    });
    try {
      final result = await widget.onInvite(
        StaffInvite(
          name: _name.text.trim(),
          phone: phone,
          email: _email.text.trim(),
          role: _role,
          departmentId: _department,
          specialization: _role == 'Doctor' ? _speciality.text.trim() : '',
        ),
      );
      if (!mounted) return;
      for (final c in [_name, _phone, _email, _speciality]) {
        c.clear();
      }
      setState(() => _result = result);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = adminErrorMessage(t, error, t.usersInviteFailed),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final result = _result;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.usersInvite,
            description: t.usersInviteIntro,
            icon: LucideIcons.userPlus,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x5,
              0,
              AppSpacing.x5,
              AppSpacing.x5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  HmsAlert(tone: AlertTone.danger, title: _error!),
                  const SizedBox(height: AppSpacing.x3),
                ],
                if (result != null) ...[
                  InviteLinkCard(result: result),
                  const SizedBox(height: AppSpacing.x3),
                ],
                HmsTextField(
                  label: t.usersFullName,
                  controller: _name,
                  required: true,
                ),
                const SizedBox(height: AppSpacing.x3),
                HmsTextField(
                  label: t.usersMobile,
                  controller: _phone,
                  required: true,
                  hint: t.usersMobileHint,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: AppSpacing.x3),
                HmsTextField(
                  label: t.usersEmail,
                  controller: _email,
                  hint: t.usersEmailHint,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.x3),
                Text(t.usersRole, style: AppTypography.small()),
                const SizedBox(height: AppSpacing.x2),
                ChoiceWrap<String>(
                  options: [for (final r in staffRoles) (r, roleLabel(t, r))],
                  selected: _role,
                  onSelected: (role) => setState(() => _role = role),
                ),
                if (_role == 'Doctor') ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsTextField(
                    label: t.usersSpeciality,
                    controller: _speciality,
                    hint: t.usersSpecialityHint,
                  ),
                ],
                if (widget.departments.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.x3),
                  Text(t.usersDepartment, style: AppTypography.small()),
                  const SizedBox(height: AppSpacing.x2),
                  ChoiceWrap<int?>(
                    options: [
                      (null, t.usersAllDepartments),
                      for (final d in widget.departments) (d.id, d.name),
                    ],
                    selected: _department,
                    onSelected: (id) => setState(() => _department = id),
                  ),
                  Text(t.usersDepartmentHint, style: AppTypography.caption()),
                ],
                const SizedBox(height: AppSpacing.x4),
                HmsButton(
                  label: t.usersSend,
                  icon: LucideIcons.send,
                  surface: HmsSurface.card,
                  onPressed: _saving ? null : _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chips for a single choice, on the teal card.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.x2,
    runSpacing: AppSpacing.x2,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          showCheckmark: false,
          backgroundColor: AppColors.cardButton,
          selectedColor: AppColors.brand400,
          side: const BorderSide(color: AppColors.onCardLineStrong),
          labelStyle: AppTypography.small(color: AppColors.onCard),
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

/// What was chosen in a person's manage sheet.
sealed class StaffAction {
  const StaffAction();
}

class ChangeRole extends StaffAction {
  const ChangeRole(this.role);
  final String role;
}

class ChangeDepartment extends StaffAction {
  const ChangeDepartment(this.departmentId);
  final int? departmentId;
}

class ToggleAccess extends StaffAction {
  const ToggleAccess();
}

class ResendInvite extends StaffAction {
  const ResendInvite();
}

/// The web's per-row role select, department select, access button and
/// "New link", in one sheet. Each choice closes it and applies at once,
/// as the web's selects save on change.
Future<StaffAction?> showStaffManageSheet(
  BuildContext context, {
  required StaffMember member,
  required List<Department> departments,
}) {
  final t = context.l10n;
  return showHmsModal<StaffAction>(
    context,
    title: member.name,
    description: [?member.username, ?member.employeeId].join(' · '),
    body: Builder(
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.usersRole, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x2),
          ChoiceWrap<String?>(
            options: [for (final r in staffRoles) (r, roleLabel(t, r))],
            selected: member.role,
            onSelected: (role) {
              if (role != null && role != member.role) {
                Navigator.of(sheet).pop(ChangeRole(role));
              }
            },
          ),
          const SizedBox(height: AppSpacing.x4),
          Text(t.usersDepartment, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x2),
          ChoiceWrap<int?>(
            options: [
              (null, t.usersAllDepartments),
              for (final d in departments) (d.id, d.name),
            ],
            selected: member.departmentId,
            onSelected: (id) {
              if (id != member.departmentId) {
                Navigator.of(sheet).pop(ChangeDepartment(id));
              }
            },
          ),
          const SizedBox(height: AppSpacing.x5),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: [
              if (member.invitePending && member.membershipActive)
                HmsButton(
                  label: t.usersNewLink,
                  icon: LucideIcons.link,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: () =>
                      Navigator.of(sheet).pop(const ResendInvite()),
                ),
              HmsButton(
                label: member.membershipActive
                    ? t.usersRemoveAccess
                    : t.usersRestoreAccess,
                variant: member.membershipActive
                    ? HmsButtonVariant.danger
                    : HmsButtonVariant.primary,
                surface: HmsSurface.card,
                onPressed: () => Navigator.of(sheet).pop(const ToggleAccess()),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
