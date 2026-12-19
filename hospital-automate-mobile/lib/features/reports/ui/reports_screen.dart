import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/record_loader.dart';
import '../../patient/ui/patient_ui.dart';
import '../data/reports_repository.dart';

/// `/reports` (web reports.jsx): operational and financial figures for the
/// hospital, counted on the server, for the chosen period.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final _services = AppScope.read(context);
  ReportPeriod _period = ReportPeriod.today;
  late final RecordLoader<ReportBundle> _loader = RecordLoader(
    () => _services.reports.load(
      _services.session.activeHospitalId ?? 0,
      _period,
    ),
  );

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

  String _periodLabel(AppLocalizations t, ReportPeriod p) => switch (p) {
    ReportPeriod.today => t.rpToday,
    ReportPeriod.week => t.rpWeek,
    ReportPeriod.month => t.rpMonth,
    ReportPeriod.year => t.rpYear,
  };

  void _choose(ReportPeriod p) {
    setState(() => _period = p);
    _loader.load();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final hospital = _services.session.state.activeHospital?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: t.navReports, description: t.rpIntro(hospital)),
        const SizedBox(height: AppSpacing.x3),
        Wrap(
          spacing: AppSpacing.x2,
          runSpacing: AppSpacing.x2,
          children: [
            for (final p in ReportPeriod.values)
              ChoiceChip(
                key: ValueKey('rp-period-${p.name}'),
                label: Text(_periodLabel(t, p)),
                selected: p == _period,
                onSelected: (_) => _choose(p),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.x4),
        RecordSection<ReportBundle>(
          loader: _loader,
          builder: (context, bundle) => _report(t, bundle, hospital),
        ),
      ],
    );
  }

  Widget _report(AppLocalizations t, ReportBundle b, String hospital) {
    final f = b.figures;
    Widget gap() => const SizedBox(height: AppSpacing.x4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.failed) ...[
          HmsAlert(tone: AlertTone.warning, title: t.rpPartial),
          gap(),
        ],
        _heading(t.rpOverview),
        StatTileGrid(
          children: [
            StatTile(
              label: t.rpPatients,
              value: '${f?.patients ?? 0}',
              icon: LucideIcons.users,
              hint: t.rpPatientsSub,
            ),
            StatTile(
              label: t.rpDoctors,
              value: '${f?.doctors ?? b.doctors.length}',
              icon: LucideIcons.stethoscope,
              tone: HmsTone.success,
              hint: t.rpDoctorsSub,
            ),
            StatTile(
              label: t.rpAppointments,
              value: '${f?.appointments ?? 0}',
              icon: LucideIcons.calendarDays,
              tone: HmsTone.warning,
              hint: t.rpInPeriod(_periodLabel(t, _period)),
            ),
            StatTile(
              label: t.rpPrescriptions,
              value: '${b.prescriptions}',
              icon: LucideIcons.receipt,
              hint: t.rpPrescriptionsSub,
            ),
          ],
        ),
        gap(),
        _heading(t.rpFinancial),
        _financial(t, f),
        gap(),
        _appointments(t, f),
        gap(),
        _beds(t, f),
        gap(),
        _doctors(t, b.doctors),
        gap(),
        _labs(t, b.labTests),
        gap(),
        _card(
          t.rpActivity,
          LucideIcons.activity,
          t.rpActivityFor(hospital),
          // No activity feed API yet; like the web, nothing is listed.
          const SizedBox.shrink(),
        ),
        gap(),
        _card(
          t.rpPeriod,
          LucideIcons.calendarRange,
          '${_periodLabel(t, _period)} • $hospital',
          Text(t.rpIsolated, style: AppTypography.small()),
        ),
      ],
    );
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x2),
    child: Text(text, style: AppTypography.cardTitle()),
  );

  Widget _financial(AppLocalizations t, ReportFigures? f) {
    String money(double amount) =>
        f != null && f.revenueHidden ? t.rpRestricted : formatRupees(amount);
    return StatTileGrid(
      children: [
        StatTile(
          label: t.rpTotalRevenue,
          value: money(f?.totalRevenue ?? 0),
          icon: LucideIcons.wallet,
          tone: HmsTone.success,
          hint: t.rpTotalRevenueSub,
        ),
        StatTile(
          label: t.rpPharmacy,
          value: money(f?.pharmacyRevenue ?? 0),
          icon: LucideIcons.pill,
          hint: t.rpPharmacySub,
        ),
        StatTile(
          // Lab tests carry no price in this system (as the web says).
          label: t.rpLaboratory,
          value: t.rpNotTracked,
          icon: LucideIcons.flaskConical,
          hint: t.rpLaboratorySub,
        ),
        StatTile(
          label: t.rpBills,
          value: '${f?.bills ?? 0}',
          icon: LucideIcons.receipt,
          tone: HmsTone.warning,
          hint: t.rpBillsSub('${f?.paidBills ?? 0}', '${f?.pendingBills ?? 0}'),
        ),
      ],
    );
  }

  Widget _card(String title, IconData icon, String intro, Widget child) =>
      HmsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HmsCardHeader(title: title, icon: icon),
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
                  Text(intro, style: AppTypography.small()),
                  const SizedBox(height: AppSpacing.x3),
                  child,
                ],
              ),
            ),
          ],
        ),
      );

  Widget _bar(String label, int value, int total, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.x3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTypography.small())),
            Text('$value', style: AppTypography.body(weight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: AppSpacing.x1),
        LinearProgressIndicator(
          value: total == 0 ? 0 : (value / total).clamp(0, 1).toDouble(),
          color: color,
          minHeight: 6,
        ),
      ],
    ),
  );

  Widget _appointments(AppLocalizations t, ReportFigures? f) {
    final total = f?.appointments ?? 0;
    return _card(
      t.rpAppointmentReport,
      LucideIcons.calendarCheck,
      t.rpAppointmentIntro,
      Column(
        children: [
          _bar(t.rpCompleted, f?.completed ?? 0, total, AppColors.green600),
          _bar(t.rpWaiting, f?.waiting ?? 0, total, AppColors.amber600),
          _bar(t.rpConfirmed, f?.confirmed ?? 0, total, AppColors.brand600),
        ],
      ),
    );
  }

  Widget _beds(AppLocalizations t, ReportFigures? f) {
    final total = f?.totalBeds ?? 0;
    final occupied = f?.occupiedBeds ?? 0;
    final percent = total == 0 ? 0 : (occupied / total * 100).round();
    return _card(
      t.rpBedReport,
      LucideIcons.bedDouble,
      t.rpBedIntro,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatTileGrid(
            children: [
              StatTile(
                label: t.rpTotal,
                value: '$total',
                icon: LucideIcons.bedDouble,
              ),
              StatTile(
                label: t.rpAvailable,
                value: '${f?.availableBeds ?? 0}',
                icon: LucideIcons.bedSingle,
                tone: HmsTone.success,
              ),
              StatTile(
                label: t.rpOccupied,
                value: '$occupied',
                icon: LucideIcons.bed,
                tone: HmsTone.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x3),
          _bar(t.rpOccupancy('$percent'), occupied, total, AppColors.amber600),
        ],
      ),
    );
  }

  Widget _row(String title, String subtitle, String status) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.x2),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.body(weight: FontWeight.w600)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: AppTypography.small()),
            ],
          ),
        ),
        if (status.isNotEmpty) StatusBadge(status: status),
      ],
    ),
  );

  Widget _doctors(AppLocalizations t, List<ReportDoctor> doctors) => _card(
    t.rpDoctorDepartments,
    LucideIcons.stethoscope,
    t.rpDoctorDepartmentsIntro,
    doctors.isEmpty
        ? HmsEmptyState(compact: true, title: t.rpNone)
        : HmsDividedColumn(
            children: [
              for (final d in doctors) _row(d.name, d.department, d.status),
            ],
          ),
  );

  Widget _labs(AppLocalizations t, List<ReportLabTest> tests) => _card(
    t.rpLabReport,
    LucideIcons.flaskConical,
    t.rpLabIntro,
    tests.isEmpty
        ? HmsEmptyState(compact: true, title: t.rpNone)
        : HmsDividedColumn(
            children: [
              for (final l in tests)
                _row(l.test, t.rpLabLine('${l.id}', l.patient), l.status),
            ],
          ),
  );
}
