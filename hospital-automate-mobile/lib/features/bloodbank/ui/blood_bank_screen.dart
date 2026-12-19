import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/blood_bank_repository.dart';
import 'blood_request_form.dart';

/// Stock this close to expiry flags its group (web: 7 days).
const _expiringDays = 7;

typedef _BloodBankData = ({List<BloodLot> lots, List<BloodRequest> requests});

/// `/blood-bank` (web BloodBank.jsx): stock by blood group, requests with
/// approve / issue / reject, and the inventory lots.
class BloodBankScreen extends StatefulWidget {
  const BloodBankScreen({super.key});

  @override
  State<BloodBankScreen> createState() => _BloodBankScreenState();
}

class _BloodBankScreenState extends State<BloodBankScreen> {
  late final _services = AppScope.read(context);
  late final RecordLoader<_BloodBankData> _loader = RecordLoader(_load);
  ({String text, bool failed})? _notice;
  String? _busy;

  int get _hospitalId => _services.session.activeHospitalId ?? 0;

  Future<_BloodBankData> _load() async {
    final repo = _services.bloodBank;
    final results = await Future.wait([
      repo.inventory(_hospitalId),
      repo.requests(_hospitalId),
    ]);
    return (
      lots: results[0] as List<BloodLot>,
      requests: results[1] as List<BloodRequest>,
    );
  }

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

  void _say(String text, {bool failed = false}) =>
      setState(() => _notice = (text: text, failed: failed));

  Future<void> _edit([BloodRequest? request]) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final saved = await showBloodRequestForm(context, editing: request);
    if (saved != true || !mounted) return;
    _say(request == null ? t.bbCreated : t.bbUpdated);
    await _loader.load();
  }

  Future<void> _delete(BloodRequest r) async {
    final t = context.l10n;
    setState(() => _notice = null);
    final ok = await showHmsConfirm(
      context,
      title: t.bbDeleteTitle,
      message: t.bbDeleteMsg(r.patientName),
      confirmLabel: t.apptDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _services.bloodBank.deleteRequest(r.id);
      if (!mounted) return;
      _say(t.bbDeleted);
      await _loader.load();
    } on Object catch (error) {
      if (mounted) _say(bookingErrorMessage(t, error), failed: true);
    }
  }

  Future<void> _act(BloodRequest r, BloodAction action) async {
    final t = context.l10n;
    final component = bloodComponentLabel(t, r.component);
    final (title, message, label, done) = switch (action) {
      BloodAction.approve => (
        t.bbApproveTitle,
        t.bbApproveMsg('${r.units}', r.bloodGroup, component, r.patientName),
        t.bbApprove,
        t.bbApproved,
      ),
      BloodAction.issue => (
        t.bbIssueTitle,
        t.bbIssueMsg('${r.units}', r.bloodGroup, component, r.patientName),
        t.bbIssue,
        t.bbIssued,
      ),
      BloodAction.reject => (
        t.bbRejectTitle,
        t.bbRejectMsg(r.patientName),
        t.bbReject,
        t.bbRejected,
      ),
    };
    setState(() => _notice = null);
    final ok = await showHmsConfirm(
      context,
      title: title,
      message: message,
      confirmLabel: label,
      destructive: action == BloodAction.reject,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = '${action.name}-${r.id}');
    try {
      await _services.bloodBank.act(r.id, action);
      if (!mounted) return;
      _say(done);
      await _loader.load();
    } on Object catch (error) {
      if (mounted) _say(bookingErrorMessage(t, error), failed: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = _services.session.state.activeHospital?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navBloodBank,
          description: t.bbIntro(hospital),
          actions: [
            HmsButton(
              label: t.refresh,
              icon: LucideIcons.refreshCw,
              variant: HmsButtonVariant.secondary,
              onPressed: _loader.load,
            ),
            HmsButton(
              key: const ValueKey('bb-new'),
              label: t.bbNewRequest,
              icon: LucideIcons.plus,
              onPressed: _edit,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        if (_notice case final notice?) ...[
          HmsAlert(
            tone: notice.failed ? AlertTone.danger : AlertTone.success,
            title: notice.text,
          ),
          const SizedBox(height: AppSpacing.x4),
        ],
        RecordSection<_BloodBankData>(
          loader: _loader,
          builder: (context, data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _stock(t, data.lots),
              const SizedBox(height: AppSpacing.x4),
              _requests(t, data.requests),
              const SizedBox(height: AppSpacing.x4),
              _lots(t, data.lots),
            ],
          ),
        ),
      ],
    );
  }

  /// Units by blood group across components (web stock overview).
  Widget _stock(AppLocalizations t, List<BloodLot> lots) {
    final now = today();
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.bbStockTitle, icon: LucideIcons.droplet),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.x4,
              0,
              AppSpacing.x4,
              AppSpacing.x4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.bbStockIntro, style: AppTypography.small()),
                const SizedBox(height: AppSpacing.x3),
                StatTileGrid(
                  children: [
                    for (final group in bloodGroups)
                      _groupTile(t, group, [
                        for (final l in lots)
                          if (l.bloodGroup == group) l,
                      ], now),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupTile(
    AppLocalizations t,
    String group,
    List<BloodLot> lots,
    DateTime now,
  ) {
    final units = lots.fold<int>(0, (sum, l) => sum + l.units);
    final expiring = lots.any((l) {
      final days = l.daysLeft(now);
      return days != null && days >= 0 && days <= _expiringDays && l.units > 0;
    });
    return KeyedSubtree(
      key: ValueKey('bb-group-$group'),
      child: StatTile(
        label: group,
        value: '$units',
        icon: LucideIcons.droplet,
        tone: expiring
            ? HmsTone.warning
            : units == 0
            ? HmsTone.danger
            : HmsTone.brand,
        hint: expiring
            ? t.bbExpiringSoon
            : units == 0
            ? t.bbNoneInStock
            : t.bbUnits,
      ),
    );
  }

  Widget _requests(AppLocalizations t, List<BloodRequest> requests) {
    final open = requests.where((r) => r.isOpen).length;
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: '${t.bbRequests} · ${t.bbOpenCount('$open')}',
            icon: LucideIcons.clipboardList,
          ),
          if (requests.isEmpty)
            HmsEmptyState(compact: true, title: t.bbNoRequests)
          else
            HmsDividedColumn(
              children: [for (final r in requests) _requestRow(t, r)],
            ),
        ],
      ),
    );
  }

  Widget _requestRow(AppLocalizations t, BloodRequest r) {
    HmsButton action(BloodAction a, String label, IconData icon) => HmsButton(
      key: ValueKey('bb-${a.name}-${r.id}'),
      label: label,
      icon: icon,
      size: HmsButtonSize.small,
      variant: a == BloodAction.issue
          ? HmsButtonVariant.primary
          : HmsButtonVariant.secondary,
      surface: HmsSurface.card,
      loading: _busy == '${a.name}-${r.id}',
      onPressed: _busy == null ? () => _act(r, a) : null,
    );
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                r.patientName.isEmpty ? '#${r.patientId}' : r.patientName,
                style: AppTypography.body(weight: FontWeight.w600),
              ),
              StatusBadge(status: r.status),
            ],
          ),
          Text(
            t.bbRequestLine(
              r.bloodGroup,
              bloodComponentLabel(t, r.component),
              '${r.units}',
            ),
            style: AppTypography.small(),
          ),
          if (r.createdAt != null)
            Text(formatDateTime(t, r.createdAt), style: AppTypography.small()),
          if (r.isRequested || r.isApproved)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.x2),
              child: Wrap(
                spacing: AppSpacing.x2,
                runSpacing: AppSpacing.x2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (r.isRequested) ...[
                    action(BloodAction.approve, t.bbApprove, LucideIcons.check),
                    action(BloodAction.reject, t.bbReject, LucideIcons.x),
                    IconButton(
                      key: ValueKey('bb-edit-${r.id}'),
                      tooltip: t.bbEditRequest,
                      icon: const Icon(LucideIcons.pencil, size: 18),
                      onPressed: () => _edit(r),
                    ),
                    IconButton(
                      key: ValueKey('bb-delete-${r.id}'),
                      tooltip: t.bbDeleteRequest,
                      icon: const Icon(LucideIcons.trash2, size: 18),
                      onPressed: () => _delete(r),
                    ),
                  ],
                  if (r.isApproved)
                    action(
                      BloodAction.issue,
                      t.bbIssue,
                      LucideIcons.packageCheck,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _lots(AppLocalizations t, List<BloodLot> lots) {
    final now = today();
    return HmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(title: t.bbLots, icon: LucideIcons.package),
          if (lots.isEmpty)
            HmsEmptyState(compact: true, title: t.bbNoLots)
          else
            HmsDividedColumn(
              children: [
                for (final l in lots)
                  Padding(
                    padding: AppSpacing.cardRow,
                    child: Text(
                      t.bbLotLine(
                            l.bloodGroup,
                            bloodComponentLabel(t, l.component),
                            '${l.units}',
                            formatDay(t, l.expiryDate),
                          ) +
                          ((l.daysLeft(now) ?? 0) < 0 ? t.bbExpired : ''),
                      style: AppTypography.small(),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
