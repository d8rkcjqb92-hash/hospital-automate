import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_text_field.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../operations/ops_ui.dart';
import '../data/admin_models.dart';
import '../data/audit_details.dart';
import 'nurse_duty_screen.dart' show isoDay;

const _pageSize = 50;

/// AuditLog.jsx: the hospital's audit trail, newest first, filtered by
/// action, record type, user and dates, 50 rows a page. Read only; the
/// server lets only the hospital's Admin read it.
class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen>
    with PullToRefresh<AuditLogScreen> {
  late final _services = AppScope.read(context);
  final _action = TextEditingController();
  final _model = TextEditingController();
  final _user = TextEditingController();
  String _from = '';
  String _to = '';
  AuditFilter _filter = const AuditFilter();
  int _page = 1;
  AuditPage? _data;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void dispose() {
    _action.dispose();
    _model.dispose();
    _user.dispose();
    super.dispose();
  }

  @override
  Future<void> reload() async {
    final hospitalId = _services.session.activeHospitalId;
    if (hospitalId == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _services.admin.searchAudit(
        hospitalId,
        _filter,
        page: _page,
      );
      if (mounted) setState(() => _data = data);
    } catch (error) {
      if (!mounted) return;
      // Read after the request, never during initState.
      final t = context.l10n;
      setState(() {
        _data = const AuditPage(rows: [], count: 0);
        _error = error is ApiException && error.statusCode == 403
            ? t.auditForbidden
            : apiErrorMessage(t, error);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _search(AuditFilter filter) {
    _action.text = filter.action;
    _model.text = filter.model;
    _user.text = filter.user;
    setState(() {
      _from = filter.from;
      _to = filter.to;
      _filter = filter;
      _page = 1;
    });
    reload();
  }

  void _apply() => _search(
    AuditFilter(
      action: _action.text.trim(),
      model: _model.text.trim(),
      user: _user.text.trim(),
      from: _from,
      to: _to,
    ),
  );

  void _goTo(int page) {
    setState(() => _page = page);
    reload();
  }

  Future<void> _pickDate({required bool from}) async {
    final current = DateTime.tryParse(from ? _from : _to) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() => from ? _from = isoDay(picked) : _to = isoDay(picked));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = AppScope.of(context).session.state.activeHospital;
    final data = _data;
    final pages = data == null
        ? 1
        : ((data.count + _pageSize - 1) ~/ _pageSize).clamp(1, 1 << 30);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navAuditLog,
          description: hospital == null
              ? t.auditIntro
              : t.auditIntroHospital(hospital.name),
          actions: [
            HmsButton(
              label: t.refresh,
              icon: LucideIcons.refreshCw,
              variant: HmsButtonVariant.secondary,
              onPressed: _loading ? null : reload,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x4),
        ],
        HmsCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.x5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HmsTextField(
                  label: t.auditAction,
                  controller: _action,
                  placeholder: t.auditActionHint,
                ),
                const SizedBox(height: AppSpacing.x3),
                HmsTextField(
                  label: t.auditRecordType,
                  controller: _model,
                  placeholder: t.auditModelHint,
                ),
                const SizedBox(height: AppSpacing.x3),
                HmsTextField(
                  label: t.auditUser,
                  controller: _user,
                  placeholder: t.auditUserHint,
                ),
                const SizedBox(height: AppSpacing.x3),
                Wrap(
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final (isFrom, label, value) in [
                      (true, t.auditFrom, _from),
                      (false, t.auditTo, _to),
                    ])
                      HmsButton(
                        label:
                            '$label: ${value.isEmpty ? t.auditAnyDate : value}',
                        icon: LucideIcons.calendar,
                        size: HmsButtonSize.small,
                        variant: HmsButtonVariant.secondary,
                        surface: HmsSurface.card,
                        onPressed: () => _pickDate(from: isFrom),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x4),
                Wrap(
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  children: [
                    HmsButton(
                      label: t.auditClear,
                      variant: HmsButtonVariant.ghost,
                      surface: HmsSurface.card,
                      onPressed: () => _search(const AuditFilter()),
                    ),
                    HmsButton(
                      label: t.auditRemoved,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      onPressed: () => _search(AuditFilter.removed),
                    ),
                    HmsButton(
                      label: t.auditApply,
                      surface: HmsSurface.card,
                      onPressed: _apply,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        HmsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (data == null || (_loading && data.rows.isEmpty))
                HmsLoading(label: t.loading)
              else if (data.rows.isEmpty)
                HmsEmptyState(
                  icon: LucideIcons.history,
                  title: _error != null
                      ? t.adminAuditUnavailable
                      : t.auditNoMatch,
                )
              else
                HmsDividedColumn(
                  children: [
                    for (final row in data.rows)
                      _AuditRow(key: ValueKey('audit-${row.id}'), entry: row),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.auditPageOf(
                          '$_page',
                          '$pages',
                          '${data?.count ?? 0}',
                        ),
                        style: AppTypography.caption(),
                      ),
                    ),
                    HmsButton(
                      label: t.auditPrevious,
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      onPressed: _page > 1 && !_loading
                          ? () => _goTo(_page - 1)
                          : null,
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    HmsButton(
                      label: t.auditNext,
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      onPressed: _page < pages && !_loading
                          ? () => _goTo(_page + 1)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One audit row: action, record, when · user · IP, then the details.
class _AuditRow extends StatelessWidget {
  const _AuditRow({super.key, required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final when = entry.createdAt == null
        ? ''
        : DateFormat.yMMMd(t.localeName)
              .add_jm()
              .format(entry.createdAt!.toLocal());
    final who =
        entry.username ??
        (entry.userId != null
            ? t.adminUserId('${entry.userId}')
            : t.auditSystem);
    final record = [
      entry.modelName ?? '',
      if (entry.objectId?.isNotEmpty ?? false) '#${entry.objectId}',
    ].where((s) => s.isNotEmpty).join(' ');
    final details = readAuditDetails(entry.details);
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.action,
            style: AppTypography.small(weight: FontWeight.w600),
          ),
          if (record.isNotEmpty) Text(record, style: AppTypography.small()),
          Text(
            [
              when,
              who,
              if (entry.ipAddress != null) t.auditIp(entry.ipAddress!),
            ].where((s) => s.isNotEmpty).join(' · '),
            style: AppTypography.caption(),
          ),
          if (details != null) _DetailsBlock(details: details),
        ],
      ),
    );
  }
}

class _DetailsBlock extends StatelessWidget {
  const _DetailsBlock({required this.details});

  final AuditDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final style = AppTypography.caption(color: AppColors.onCard);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.x1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.reason != null)
            Text('${t.auditReason}: ${details.reason}', style: style),
          for (final (field, from, to) in details.changes)
            Text('$field: $from → $to', style: style),
          if (details.before.isNotEmpty)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              dense: true,
              title: Text(t.auditValuesBefore, style: style),
              children: [
                for (final (field, value) in details.before)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('$field: $value', style: style),
                  ),
              ],
            ),
          if (details.text != null)
            Text(
              details.text!,
              style: style,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
