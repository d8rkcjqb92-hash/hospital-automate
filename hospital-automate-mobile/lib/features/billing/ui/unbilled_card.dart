import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../doctor/ui/doctor_ui.dart' show today;
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../../reception/ui/appointment_form.dart' show bookingErrorMessage;
import '../data/billing_extras.dart';

/// How far back the server looks for unbilled work.
const _maxDaysBack = 90;

/// Web UnbilledWork card (B-2/B-3): consultations, tests and studies the
/// server skipped for want of a price, and charges left on cancelled bills.
/// Hidden when there is nothing to bill.
class UnbilledCard extends StatefulWidget {
  const UnbilledCard({super.key, required this.onCharged});

  /// Work was billed, so bills changed.
  final VoidCallback onCharged;

  @override
  State<UnbilledCard> createState() => _UnbilledCardState();
}

class _UnbilledCardState extends State<UnbilledCard> {
  late final _services = AppScope.read(context);
  late final RecordLoader<List<UnbilledWork>> _loader = RecordLoader(
    () => _services.billingExtras.unbilled(_hospitalId, since: _since),
  );
  late final bool _canCharge = pricingRoles.contains(
    _services.session.state.activeRole,
  );
  DateTime? _since;
  bool _charging = false;
  ({String text, bool failed})? _notice;

  int get _hospitalId => _services.session.activeHospitalId ?? 0;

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

  Future<void> _pickSince() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _since ?? now,
      firstDate: now.subtract(const Duration(days: _maxDaysBack)),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => _since = picked);
    await _loader.load();
  }

  /// Bills priced work, or exactly [row] (a cancelled bill's charge).
  Future<void> _charge({UnbilledWork? row, required int count}) async {
    final t = context.l10n;
    final reason = row == null || row.cancelReason.isEmpty
        ? t.unbNoReason
        : row.cancelReason;
    final ok = await showHmsConfirm(
      context,
      title: row == null ? t.unbBillAllTitle('$count') : t.unbBillAgainTitle,
      message: row == null
          ? t.unbBillAllMsg
          : t.unbBillAgainMsg(row.cancelledInvoice, reason),
      confirmLabel: row == null ? t.unbBillThem : t.unbBillIt,
    );
    if (!ok || !mounted) return;
    setState(() {
      _charging = true;
      _notice = null;
    });
    try {
      final billed = await _services.billingExtras.chargeUnbilled(
        _hospitalId,
        since: _since,
        items: row == null ? null : [(kind: row.kind, id: row.id)],
      );
      if (!mounted) return;
      setState(() => _notice = (text: t.unbBilled('$billed'), failed: false));
      widget.onCharged();
      await _loader.load();
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _notice = (text: bookingErrorMessage(t, error), failed: true),
        );
      }
    } finally {
      if (mounted) setState(() => _charging = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _loader,
    builder: (context, _) {
      final rows = _loader.data;
      // Like the web: nothing to show until there is work (or an error).
      if (_loader.error == null && (rows == null || rows.isEmpty)) {
        return _notice == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.x4),
                child: HmsAlert(tone: AlertTone.success, title: _notice!.text),
              );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.x4),
        child: _card(context.l10n, rows ?? const []),
      );
    },
  );

  Widget _card(AppLocalizations t, List<UnbilledWork> rows) {
    final priced = rows.where((r) => r.billableInBulk).length;
    return HmsCard(
      key: const ValueKey('unbilled-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HmsCardHeader(
            title: t.unbTitle('${rows.length}'),
            icon: LucideIcons.receiptText,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.unbIntro, style: AppTypography.small()),
                const SizedBox(height: AppSpacing.x3),
                Wrap(
                  spacing: AppSpacing.x2,
                  runSpacing: AppSpacing.x2,
                  children: [
                    HmsButton(
                      key: const ValueKey('unbilled-since'),
                      label: '${t.unbSince}: ${formatDay(t, _since)}',
                      icon: LucideIcons.calendarDays,
                      size: HmsButtonSize.small,
                      variant: HmsButtonVariant.secondary,
                      surface: HmsSurface.card,
                      onPressed: _pickSince,
                    ),
                    if (_canCharge)
                      HmsButton(
                        key: const ValueKey('unbilled-bill-all'),
                        label: t.unbBillPriced('$priced'),
                        size: HmsButtonSize.small,
                        surface: HmsSurface.card,
                        loading: _charging,
                        onPressed: priced == 0 || _charging
                            ? null
                            : () => _charge(count: priced),
                      ),
                  ],
                ),
                if (_notice case final notice?) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(
                    tone: notice.failed ? AlertTone.danger : AlertTone.success,
                    title: notice.text,
                  ),
                ],
                if (_loader.error != null) ...[
                  const SizedBox(height: AppSpacing.x3),
                  HmsAlert(
                    tone: AlertTone.danger,
                    title: bookingErrorMessage(t, _loader.error!),
                  ),
                ],
              ],
            ),
          ),
          HmsDividedColumn(children: [for (final r in rows) _row(t, r)]),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations t, UnbilledWork r) {
    final kind = switch (r.kind) {
      'consultation' => t.unbConsultation,
      'imaging' => t.unbImaging,
      _ => t.unbLab,
    };
    return Padding(
      padding: AppSpacing.cardRow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.service, style: AppTypography.body(weight: FontWeight.w600)),
          Text('$kind #${r.id} · ${r.date}', style: AppTypography.small()),
          if (r.fromCancelledBill)
            Text(
              t.unbOnCancelled(
                r.cancelledInvoice,
                r.cancelReason.isEmpty ? t.unbNoReason : r.cancelReason,
              ),
              style: AppTypography.small(),
            ),
          const SizedBox(height: AppSpacing.x1),
          Wrap(
            spacing: AppSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                status: r.priced ? 'Paid' : 'Pending',
                label: r.priced ? t.unbPriced : t.unbNeedsPrice,
              ),
              if (_canCharge && r.fromCancelledBill && r.priced)
                HmsButton(
                  key: ValueKey('unbilled-bill-${r.kind}-${r.id}'),
                  label: t.unbBill,
                  size: HmsButtonSize.small,
                  variant: HmsButtonVariant.secondary,
                  surface: HmsSurface.card,
                  onPressed: _charging ? null : () => _charge(row: r, count: 1),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
