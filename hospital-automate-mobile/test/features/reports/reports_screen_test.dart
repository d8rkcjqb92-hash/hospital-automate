import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/reports/data/reports_repository.dart';

import '../../support/test_app.dart';
import '../laboratory/lab_logic_test.dart' show roleSession;

// /reports, web parity (src/pages/reports.jsx). Synthetic data only.

ReportFigures figures({Object? revenue = 4500.5}) => ReportFigures({
  'patients': {'total': 120},
  'doctors': {'total': 7},
  'appointments': {'period_total': 10, 'completed': 6, 'scheduled': 3},
  'queue': {'waiting': 1},
  'billing': {
    'period_invoices': 9,
    'paid': 5,
    'unpaid': 2,
    'partial': 1,
    'period_revenue': revenue,
  },
  'pharmacy': {'period_revenue': revenue == null ? null : 500},
  'ipd': {'total_beds': 20, 'available_beds': 5, 'occupied_beds': 15},
});

ReportBundle bundle({ReportFigures? f, bool failed = false}) => (
  figures: f ?? figures(),
  doctors: const [
    (id: 1, name: 'Dr Synthetic', department: 'Cardiology', status: 'Active'),
  ],
  labTests: const [
    (id: 31, test: 'Synthetic CBC', patient: 'Test Patient', status: 'Pending'),
  ],
  prescriptions: 42,
  failed: failed,
);

Future<FakeReportsRepository> openReports(
  WidgetTester tester, {
  ReportBundle? data,
  String role = 'Admin',
  Size size = phoneSize,
}) async {
  final repo = FakeReportsRepository(bundle: data ?? bundle());
  await pumpApp(
    tester,
    testServices(
      session: roleSession(role, {'Dashboard.View', 'Reports.View'}),
      reports: repo,
    ),
    size: size,
    location: '/reports',
  );
  return repo;
}

void main() {
  testWidgets('figures come from the server for the period', (tester) async {
    final repo = await openReports(tester);
    expect(repo.periods, [ReportPeriod.today]);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('In Today'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('5 paid • 3 pending'), findsOneWidget);
    expect(find.text('Not tracked'), findsOneWidget);
    expect(find.text('Occupancy 75%'), findsOneWidget);
    expect(find.text('Dr Synthetic'), findsOneWidget);
    expect(find.text('LAB-31 · Test Patient'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('rp-period-month')));
    await tester.tap(find.byKey(const ValueKey('rp-period-month')));
    await tester.pumpAndSettle();
    expect(repo.periods.last, ReportPeriod.month);
    expect(find.text('In This Month'), findsOneWidget);
  });

  testWidgets('money is restricted when the server blanks it', (tester) async {
    await openReports(tester, data: bundle(f: figures(revenue: null)));
    expect(find.text('Restricted'), findsNWidgets(2));
  });

  testWidgets('a part that failed to load is reported', (tester) async {
    await openReports(tester, data: bundle(failed: true));
    expect(find.text('Some report data could not be loaded.'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
  });

  testWidgets('the page lays out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openReports(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'page $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
