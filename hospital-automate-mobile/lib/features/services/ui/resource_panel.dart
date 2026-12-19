import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/data/json_read.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/hospital_services_repository.dart';
import 'service_configs.dart';
import 'service_form.dart';

/// Template text shown in a row (web: first 120 characters).
const _truncateAt = 120;

/// Web ResourcePanel: one hospital-service list, a form to add one, and the
/// status steps the server allows. The server enforces roles and order;
/// this only hides buttons a role cannot use and shows the server's refusal.
class ResourcePanel extends StatefulWidget {
  const ResourcePanel({super.key, required this.spec, required this.role});

  final PanelSpec spec;
  final String? role;

  @override
  State<ResourcePanel> createState() => _ResourcePanelState();
}

class _ResourcePanelState extends State<ResourcePanel> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<ServiceRow>> _loader = RecordLoader(
    () => _repo.rows(_spec.resource, _hospitalId),
  );
  ({String text, bool failed})? _notice;
  String? _busy;

  PanelSpec get _spec => widget.spec;
  HospitalServicesRepository get _repo => _services.hospitalServices;
  int get _hospitalId => _services.session.activeHospitalId ?? 0;

  bool _allowed(Set<String>? roles) =>
      roles == null || roles.contains(widget.role);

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

  Future<void> _done() async {
    setState(() => _notice = (text: context.l10n.svSaved, failed: false));
    await _loader.load();
  }

  Future<void> _create() async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await showServiceForm(
      context,
      title: _spec.createLabel(t),
      fields: _spec.fields,
      submit: (body) => _repo.create(_spec.resource, body, _hospitalId),
    );
    if (saved == true && mounted) await _done();
  }

  Future<void> _act(ActionSpec action, ServiceRow row) async {
    final t = context.l10n;
    final id = readInt(row['id']) ?? 0;
    setState(() => _notice = null);
    if (action.fields.isNotEmpty) {
      final saved = await showServiceForm(
        context,
        title: action.label(t),
        fields: action.fields,
        submit: (body) =>
            _repo.act(_spec.resource, id, action.verb, body, _hospitalId),
      );
      if (saved == true && mounted) await _done();
      return;
    }
    setState(() => _busy = '${action.verb}-$id');
    try {
      await _repo.act(_spec.resource, id, action.verb, const {}, _hospitalId);
      if (mounted) await _done();
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _notice = (text: bookingErrorMessage(t, error), failed: true),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return HmsCard(
      key: ValueKey('sv-panel-${_spec.resource}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_spec.description(t), style: AppTypography.small()),
                if (_spec.fields.isNotEmpty && _allowed(_spec.createRoles)) ...[
                  const SizedBox(height: AppSpacing.x3),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HmsButton(
                      key: ValueKey('sv-create-${_spec.resource}'),
                      label: _spec.createLabel(t),
                      icon: LucideIcons.plus,
                      size: HmsButtonSize.small,
                      surface: HmsSurface.card,
                      onPressed: _create,
                    ),
                  ),
                ],
                if (_notice case final notice?) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(
                    tone: notice.failed ? AlertTone.danger : AlertTone.success,
                    title: notice.text,
                  ),
                ],
              ],
            ),
          ),
          ListenableBuilder(
            listenable: _loader,
            builder: (context, _) => _body(t),
          ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations t) {
    final error = _loader.error;
    if (error != null) {
      final forbidden = error is ApiException && error.statusCode == 403;
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.x4,
          0,
          AppSpacing.x4,
          AppSpacing.x4,
        ),
        child: HmsAlert(
          tone: AlertTone.warning,
          title: forbidden ? t.svNotForRole : bookingErrorMessage(t, error),
        ),
      );
    }
    final rows = _loader.data;
    if (rows == null) return const LinearProgressIndicator();
    if (rows.isEmpty) return HmsEmptyState(compact: true, title: t.svNothing);
    return HmsDividedColumn(children: [for (final r in rows) _row(t, r)]);
  }

  String _value(AppLocalizations t, ColumnSpec col, Object? value) {
    if (value == null || value == '') return '—';
    if (value is bool) return value ? t.svYes : t.svNo;
    if (col.kind == ColumnKind.dateTime) {
      return formatDateTime(t, readDateTime(value));
    }
    final text = '$value';
    if (col.kind == ColumnKind.truncated && text.length > _truncateAt) {
      return '${text.substring(0, _truncateAt)}…';
    }
    return serviceValueLabel(t, text);
  }

  Widget _row(AppLocalizations t, ServiceRow row) {
    final id = readInt(row['id']) ?? 0;
    final status = '${row['status'] ?? ''}';
    final actions = [
      for (final a in _spec.actions)
        if (a.statuses.contains(status) && _allowed(a.roles)) a,
    ];
    final details = [
      for (final col in _spec.columns)
        if (col.kind != ColumnKind.status) col,
    ];
    return Padding(
      key: ValueKey('sv-row-${_spec.resource}-$id'),
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (details.isNotEmpty)
                Text(
                  _value(t, details.first, row[details.first.key]),
                  style: AppTypography.body(weight: FontWeight.w600),
                ),
              if (status.isNotEmpty) StatusBadge(status: status),
            ],
          ),
          for (final col in details.skip(1))
            Text(
              '${col.label(t)}: ${_value(t, col, row[col.key])}',
              style: AppTypography.small(),
            ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.x2),
              child: Wrap(
                spacing: AppSpacing.x2,
                runSpacing: AppSpacing.x2,
                children: [
                  for (final a in actions)
                    HmsButton(
                      key: ValueKey('sv-${_spec.resource}-${a.verb}-$id'),
                      label: a.label(t),
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      loading: _busy == '${a.verb}-$id',
                      onPressed: _busy == null ? () => _act(a, row) : null,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
