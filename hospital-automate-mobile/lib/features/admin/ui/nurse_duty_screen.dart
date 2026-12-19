import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../hospital/data/hospital_models.dart';
import '../../operations/ops_ui.dart';
import '../data/admin_models.dart';
import 'staff_admin_widgets.dart' show ChoiceWrap, adminErrorMessage;

const _shifts = ['Morning', 'Evening', 'Night'];

/// [day] as YYYY-MM-DD, the server's `shift_date`.
String isoDay(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// NurseDuty.jsx: the ward roster of a day. A nurse sees the admitted
/// patients of the wards of their own duty; only the hospital's Admin or
/// Hospital Manager may change it (the server enforces it).
class NurseDutyScreen extends StatefulWidget {
  const NurseDutyScreen({super.key});

  @override
  State<NurseDutyScreen> createState() => _NurseDutyScreenState();
}

class _NurseDutyScreenState extends State<NurseDutyScreen>
    with PullToRefresh<NurseDutyScreen> {
  late final _services = AppScope.read(context);
  DateTime _day = DateTime.now();
  List<WardDuty>? _duties;
  List<NurseOption> _nurses = const [];
  List<Ward> _wards = const [];
  int? _nurse;
  int? _ward;
  String _shift = _shifts.first;
  bool _saving = false;
  String? _error;
  String? _notice;

  int? get _hospitalId => _services.session.activeHospitalId;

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
      final results = await Future.wait<Object>([
        _services.admin.dutyRoster(hospitalId, isoDay(_day)),
        _services.admin.nurses(hospitalId),
        _services.hospital.wards(),
      ]);
      if (!mounted) return;
      setState(() {
        _duties = results[0] as List<WardDuty>;
        _nurses = results[1] as List<NurseOption>;
        _wards = results[2] as List<Ward>;
      });
    } catch (error) {
      if (mounted) {
        final t = context.l10n;
        setState(() {
          _duties = const [];
          _error = adminErrorMessage(t, error, t.dutyLoadFailed);
        });
      }
    }
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _day = picked;
      _duties = null;
    });
    await reload();
  }

  Future<void> _write(
    Future<void> Function() action,
    String fallback, {
    String? notice,
  }) async {
    final t = context.l10n;
    setState(() {
      _error = null;
      _notice = null;
    });
    try {
      await action();
      if (mounted && notice != null) setState(() => _notice = notice);
      await reload();
    } catch (error) {
      if (mounted) {
        setState(() => _error = adminErrorMessage(t, error, fallback));
      }
    }
  }

  Future<void> _assign() async {
    final hospitalId = _hospitalId;
    final nurse = _nurse;
    final ward = _ward;
    if (hospitalId == null || nurse == null || ward == null) return;
    final t = context.l10n;
    setState(() => _saving = true);
    await _write(
      () => _services.admin.assignDuty(
        hospitalId,
        nurseId: nurse,
        wardId: ward,
        shift: _shift,
        day: isoDay(_day),
      ),
      t.dutyAssignFailed,
      notice: t.dutyAssigned,
    );
    if (mounted) {
      setState(() {
        _saving = false;
        if (_notice != null) _nurse = null;
      });
    }
  }

  String _shiftLabel(AppLocalizations t, String shift) => switch (shift) {
    'Morning' => t.dutyMorning,
    'Evening' => t.dutyEvening,
    'Night' => t.dutyNight,
    _ => shift,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = AppScope.of(context).session.state.activeHospital;
    final unlinked = _nurses.where((n) => !n.linked).map((n) => n.name);
    final day = isoDay(_day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: t.navNurseDuty,
          description: t.dutyIntro(hospital?.name ?? ''),
        ),
        const SizedBox(height: AppSpacing.x4),
        for (final (message, tone) in [
          (_error, AlertTone.danger),
          (_notice, AlertTone.success),
          if (unlinked.isNotEmpty)
            (t.dutyUnlinked(unlinked.join(', ')), AlertTone.warning),
        ])
          if (message != null) ...[
            HmsAlert(tone: tone, title: message),
            const SizedBox(height: AppSpacing.x3),
          ],
        HmsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HmsCardHeader(
                title: t.dutyAssignTitle,
                description: t.dutyAssignIntro,
                icon: LucideIcons.calendarClock,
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
                    Text(t.dutyDate, style: AppTypography.small()),
                    const SizedBox(height: AppSpacing.x2),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: HmsButton(
                        label: day,
                        icon: LucideIcons.calendar,
                        variant: HmsButtonVariant.secondary,
                        surface: HmsSurface.card,
                        onPressed: _pickDay,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(t.dutyNurse, style: AppTypography.small()),
                    const SizedBox(height: AppSpacing.x2),
                    ChoiceWrap<int?>(
                      options: [for (final n in _nurses) (n.id, n.name)],
                      selected: _nurse,
                      onSelected: (id) => setState(() => _nurse = id),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(t.dutyWard, style: AppTypography.small()),
                    const SizedBox(height: AppSpacing.x2),
                    if (_wards.isEmpty)
                      Text(t.dutyNoWards, style: AppTypography.caption())
                    else
                      ChoiceWrap<int?>(
                        options: [for (final w in _wards) (w.id, w.name)],
                        selected: _ward,
                        onSelected: (id) => setState(() => _ward = id),
                      ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(t.dutyShift, style: AppTypography.small()),
                    const SizedBox(height: AppSpacing.x2),
                    ChoiceWrap<String>(
                      options: [
                        for (final s in _shifts) (s, _shiftLabel(t, s)),
                      ],
                      selected: _shift,
                      onSelected: (shift) => setState(() => _shift = shift),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: HmsButton(
                        label: t.dutyAssign,
                        surface: HmsSurface.card,
                        onPressed: _saving || _nurse == null || _ward == null
                            ? null
                            : _assign,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x5),
        HmsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HmsCardHeader(title: t.dutyOn(day)),
              if (_duties == null)
                HmsLoading(label: t.loading)
              else if (_duties!.isEmpty)
                HmsEmptyState(
                  compact: true,
                  icon: LucideIcons.calendarX,
                  title: t.dutyNone,
                )
              else
                HmsDividedColumn(
                  children: [
                    for (final duty in _duties!)
                      Padding(
                        key: ValueKey('duty-${duty.id}'),
                        padding: AppSpacing.cardRow,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    duty.nurseName,
                                    style: AppTypography.body(
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${duty.wardName} · ${_shiftLabel(t, duty.shift)}',
                                    style: AppTypography.small(),
                                  ),
                                  Text(
                                    duty.isActive
                                        ? t.dutyOnDuty
                                        : t.dutyCancelled,
                                    style: AppTypography.caption(),
                                  ),
                                ],
                              ),
                            ),
                            HmsButton(
                              label: duty.isActive
                                  ? t.dutyCancel
                                  : t.dutyRestore,
                              size: HmsButtonSize.small,
                              variant: HmsButtonVariant.secondary,
                              surface: HmsSurface.card,
                              onPressed: () => _write(
                                () => _services.admin.setDutyActive(
                                  duty.id,
                                  active: !duty.isActive,
                                ),
                                t.dutyChangeFailed,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
