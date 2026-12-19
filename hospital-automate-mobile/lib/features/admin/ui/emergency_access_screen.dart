import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../operations/ops_ui.dart';
import '../data/admin_models.dart';
import 'staff_admin_widgets.dart' show adminErrorMessage;

const _clinicalRoles = {'Doctor', 'Nurse'};
const _reviewerRoles = {'Admin', 'Hospital Manager'};
const _minReasonLength = 20;

/// "P012" or "12" -> 12; anything else -> null (EmergencyAccess.jsx).
int? parsePatientNumber(String text) {
  final digits = text.trim().replaceFirst(RegExp('^[Pp]'), '');
  return RegExp(r'^\d+$').hasMatch(digits) ? int.parse(digits) : null;
}

/// EmergencyAccess.jsx: Doctors and Nurses open time-limited access to a
/// patient outside their care with a written reason; Admins and Hospital
/// Managers review every grant. The server enforces roles and duration.
class EmergencyAccessScreen extends StatefulWidget {
  const EmergencyAccessScreen({super.key});

  @override
  State<EmergencyAccessScreen> createState() => _EmergencyAccessScreenState();
}

class _EmergencyAccessScreenState extends State<EmergencyAccessScreen>
    with PullToRefresh<EmergencyAccessScreen> {
  late final _services = AppScope.read(context);
  List<BreakGlassGrant>? _grants;
  bool _pendingOnly = true;
  String? _error;

  String? get _role => _services.session.state.activeRole;
  bool get _isClinician => _clinicalRoles.contains(_role);
  bool get _isReviewer => _reviewerRoles.contains(_role);

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  Future<void> reload() async {
    final hospitalId = _services.session.activeHospitalId;
    if (hospitalId == null || !(_isClinician || _isReviewer)) return;
    try {
      final grants = await _services.admin.breakGlassGrants(
        hospitalId,
        pendingReview: _isReviewer && _pendingOnly,
      );
      if (mounted) setState(() => _grants = grants);
    } catch (error) {
      if (!mounted) return;
      final t = context.l10n;
      setState(() {
        _grants = const [];
        _error = adminErrorMessage(t, error, apiErrorMessage(t, error));
      });
    }
  }

  Future<void> _act(Future<void> Function() call) async {
    final t = context.l10n;
    setState(() => _error = null);
    try {
      await call();
      await reload();
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = adminErrorMessage(t, error, apiErrorMessage(t, error)),
        );
      }
    }
  }

  Future<void> _review(BreakGlassGrant grant) async {
    final t = context.l10n;
    final note = _Note();
    final signed = await showHmsModal<bool>(
      context,
      title: t.bgReviewTitle,
      description: '${grant.patientName} · ${grant.username}',
      body: _NoteField(note: note, label: t.bgReviewNote),
      actions: (sheet) => [
        HmsButton(
          label: t.cancel,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        HmsButton(
          label: t.bgSignOff,
          surface: HmsSurface.card,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
      ],
    );
    if (signed == true) {
      await _act(
        () => _services.admin.reviewBreakGlass(grant.id, note.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = AppScope.of(context).session.state.activeHospital;
    final allowed = _isClinician || _isReviewer;
    final grants = _grants;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.bgTitle,
          description: t.bgIntro,
          actions: [
            if (allowed)
              HmsButton(
                label: t.refresh,
                icon: LucideIcons.refreshCw,
                variant: HmsButtonVariant.secondary,
                onPressed: reload,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (hospital == null)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.shieldAlert,
              title: t.bgSelectHospital,
            ),
          )
        else if (!allowed)
          HmsCard(
            child: HmsEmptyState(
              icon: LucideIcons.shieldAlert,
              title: t.adminNotForRole,
              description: t.bgNotForRoleBody,
            ),
          )
        else ...[
          if (_error != null) ...[
            HmsAlert(tone: AlertTone.danger, title: _error!),
            const SizedBox(height: AppSpacing.x4),
          ],
          if (_isClinician) ...[
            _OpenAccessCard(
              onOpen: (patientId, reason) => _act(
                () => _services.admin.openBreakGlass(
                  hospital.id,
                  patientId,
                  reason,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x5),
          ],
          HmsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HmsCardHeader(
                  title: _isReviewer ? t.bgGrantsAt(hospital.name) : t.bgYours,
                  icon: LucideIcons.shieldAlert,
                ),
                if (_isReviewer)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.x5,
                      0,
                      AppSpacing.x5,
                      AppSpacing.x3,
                    ),
                    child: Wrap(
                      spacing: AppSpacing.x2,
                      children: [
                        for (final (pending, label) in [
                          (true, t.bgAwaiting),
                          (false, t.bgAll),
                        ])
                          HmsButton(
                            label: label,
                            size: HmsButtonSize.small,
                            surface: HmsSurface.card,
                            variant: _pendingOnly == pending
                                ? HmsButtonVariant.primary
                                : HmsButtonVariant.secondary,
                            onPressed: () {
                              setState(() => _pendingOnly = pending);
                              reload();
                            },
                          ),
                      ],
                    ),
                  ),
                if (grants == null)
                  HmsLoading(label: t.loading)
                else if (grants.isEmpty)
                  HmsEmptyState(
                    compact: true,
                    icon: LucideIcons.shieldAlert,
                    title: _isReviewer && _pendingOnly
                        ? t.bgNothingAwaiting
                        : t.bgNone,
                  )
                else
                  HmsDividedColumn(
                    children: [
                      for (final grant in grants)
                        _GrantRow(
                          grant: grant,
                          showUser: _isReviewer,
                          onEnd: _isClinician && grant.isActive
                              ? () => _act(
                                  () => _services.admin.endBreakGlass(grant.id),
                                )
                              : null,
                          onReview: _isReviewer && grant.reviewedAt == null
                              ? () => _review(grant)
                              : null,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _OpenAccessCard extends StatefulWidget {
  const _OpenAccessCard({required this.onOpen});

  final Future<void> Function(int patientId, String reason) onOpen;

  @override
  State<_OpenAccessCard> createState() => _OpenAccessCardState();
}

class _OpenAccessCardState extends State<_OpenAccessCard> {
  final _patient = TextEditingController();
  final _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _patient.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = context.l10n;
    final patientId = parsePatientNumber(_patient.text);
    if (patientId == null) {
      setState(() => _error = t.bgPatientInvalid);
      return;
    }
    if (_reason.text.trim().length < _minReasonLength) {
      setState(() => _error = t.bgReasonShort('$_minReasonLength'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    await widget.onOpen(patientId, _reason.text.trim());
    if (!mounted) return;
    _patient.clear();
    _reason.clear();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.bgOpenTitle, description: t.bgOpenIntro),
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
                HmsTextField(
                  label: t.bgPatientNumber,
                  controller: _patient,
                  required: true,
                  placeholder: 'P012',
                ),
                const SizedBox(height: AppSpacing.x3),
                HmsTextField(
                  label: t.bgReason,
                  controller: _reason,
                  required: true,
                  hint: t.bgReasonHint('$_minReasonLength'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(tone: AlertTone.danger, title: _error!),
                ],
                const SizedBox(height: AppSpacing.x4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: HmsButton(
                    label: t.bgOpen,
                    icon: LucideIcons.shieldAlert,
                    surface: HmsSurface.card,
                    onPressed: _saving ? null : _submit,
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

class _GrantRow extends StatelessWidget {
  const _GrantRow({
    required this.grant,
    required this.showUser,
    this.onEnd,
    this.onReview,
  });

  final BreakGlassGrant grant;
  final bool showUser;
  final VoidCallback? onEnd;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final when = DateFormat.MMMd(t.localeName).add_jm();
    String time(DateTime? v) => v == null ? '—' : when.format(v.toLocal());
    final (state, tone) = grant.isActive
        ? (t.bgActive, AlertTone.danger)
        : grant.endedAt != null
        ? (t.bgEnded, AlertTone.info)
        : (t.bgExpired, AlertTone.info);
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${grant.patientName} ${grant.patientLabel}',
                  style: AppTypography.small(weight: FontWeight.w600),
                ),
              ),
              ToneBadge(label: state, tone: tone),
            ],
          ),
          Text(
            t.bgUntil(
              time(grant.createdAt),
              time(grant.endedAt ?? grant.expiresAt),
            ),
            style: AppTypography.caption(),
          ),
          if (showUser) Text(grant.username, style: AppTypography.caption()),
          Text(grant.reason, style: AppTypography.small()),
          const SizedBox(height: AppSpacing.x1),
          if (grant.reviewedAt != null)
            Text(
              [
                t.bgReviewedBy(grant.reviewedBy ?? ''),
                if (grant.reviewNote?.isNotEmpty ?? false) grant.reviewNote!,
              ].join(': '),
              style: AppTypography.caption(),
            )
          else
            ToneBadge(label: t.bgAwaiting, tone: AlertTone.warning),
          if (onEnd != null || onReview != null) ...[
            const SizedBox(height: AppSpacing.x2),
            Wrap(
              spacing: AppSpacing.x2,
              children: [
                if (onEnd != null)
                  HmsButton(
                    label: t.bgEndNow,
                    size: HmsButtonSize.small,
                    variant: HmsButtonVariant.secondary,
                    surface: HmsSurface.card,
                    onPressed: onEnd,
                  ),
                if (onReview != null)
                  HmsButton(
                    label: t.bgReview,
                    size: HmsButtonSize.small,
                    surface: HmsSurface.card,
                    onPressed: onReview,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The review note typed in the sheet (plain value, no controller).
class _Note {
  String text = '';
}

/// The sheet's note field; owns its controller for the sheet's lifetime.
class _NoteField extends StatefulWidget {
  const _NoteField({required this.note, required this.label});

  final _Note note;
  final String label;

  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => widget.note.text = _controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmsTextField(
    label: widget.label,
    controller: _controller,
    autofocus: true,
  );
}
