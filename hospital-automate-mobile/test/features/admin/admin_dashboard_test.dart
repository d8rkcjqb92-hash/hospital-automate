import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';
import 'package:hms_mobile/features/dashboard/dashboard_stats.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// AdminDashboard.jsx on the phone: the same tiles, areas, activity and
/// logs. All people and figures are synthetic.
void main() {
  late FakeAdminRepository admin;
  late FakeHospitalRepository hospital;

  const forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);

  setUp(() {
    admin = FakeAdminRepository()
      ..audit = [
        AuditEntry(
          id: 1,
          userId: 3,
          username: 'desk.test',
          action: 'patients.patient.create',
          modelName: 'patient',
          objectId: '12',
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      ]
      ..deliveryList = [
        MessageDelivery(
          id: 4,
          patientName: 'Test Patient One',
          channel: 'sms',
          status: 'skipped',
          error: 'No consent',
          attemptedAt: DateTime.utc(2026, 11, 25, 8),
        ),
      ]
      ..rightsList = [
        RightsRequest(
          id: 5,
          patientName: 'Test Patient Two',
          kindLabel: 'Erasure',
          details: 'Delete my phone number',
          dueAt: DateTime.utc(2026, 12, 1),
          overdue: true,
        ),
      ];
    hospital = FakeHospitalRepository(
      staffList: const [
        StaffMember(userId: 1, name: 'A', membershipActive: true),
        StaffMember(userId: 2, name: 'B', membershipActive: true),
        StaffMember(userId: 3, name: 'C', invitePending: true),
      ],
      departmentList: const [
        Department(id: 1, name: 'General Medicine'),
        Department(id: 2, name: 'Paediatrics'),
      ],
    );
  });

  Future<void> open(
    WidgetTester tester, {
    Set<String> permissions = allViewPermissions,
  }) => pumpApp(
    tester,
    testServices(
      session: staffSession(permissions: permissions),
      dashboard: FakeDashboardRepository(
        stats: DashboardStats.fromJson(statsJson),
      ),
      hospital: hospital,
      admin: admin,
    ),
    location: '/admin',
  );

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tiles count staff, invites, departments and doctors', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Administration'), findsWidgets);
    expect(find.text('Active staff'), findsOneWidget);
    expect(find.text('3 in total'), findsOneWidget);
    expect(find.text('Invite pending'), findsWidgets);
    expect(find.text('Departments'), findsWidgets);
    expect(find.text('1,250 patients registered'), findsOneWidget);
    expect(admin.calls, contains('recentAudit:7'));
  });

  testWidgets('areas follow the role\'s permissions and open their page', (
    tester,
  ) async {
    await open(
      tester,
      permissions: allViewPermissions.difference({'Roles.View'}),
    );

    expect(find.text('Invite staff and set roles'), findsOneWidget);
    expect(find.text('What each role is for'), findsNothing);

    await tester.tap(find.text('Invite staff and set roles'));
    await tester.pumpAndSettle();
    expect(hospital.staffSearches, isNotEmpty, reason: 'Users page opened');
  });

  testWidgets('recent activity reads like the web', (tester) async {
    await open(tester);

    final line = find.text('Patient created');
    await scrollTo(tester, line);
    expect(line, findsOneWidget);
    expect(
      find.textContaining('patient #12 · desk.test · 5 min ago'),
      findsOneWidget,
    );
  });

  testWidgets('a role without the audit trail is told so', (tester) async {
    admin.auditError = forbidden;
    await open(tester);

    final notice = find.text('Audit trail not available');
    await scrollTo(tester, notice);
    expect(notice, findsOneWidget);
  });

  testWidgets('message delivery lists attempts; 403 says not for this role', (
    tester,
  ) async {
    admin.voiceCallsError = forbidden;
    await open(tester);

    await scrollTo(tester, find.text('Message delivery'));
    expect(find.text('No consent'), findsOneWidget);
    await scrollTo(tester, find.text('Voice call fallback'));
    expect(find.text('Not available for your role'), findsOneWidget);
  });

  testWidgets('a data request is answered with an outcome and a note', (
    tester,
  ) async {
    await open(tester);

    await scrollTo(tester, find.text('Erasure'));
    expect(find.text('Overdue'), findsOneWidget);
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Refused'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText).last,
      'Record must be kept by law',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(admin.answers.single, (
      5,
      RightsOutcome.refused,
      'Record must be kept by law',
    ));
    expect(find.text('Answer recorded.'), findsOneWidget);
  });

  testWidgets('Refresh loads everything again', (tester) async {
    await open(tester);
    final before = admin.calls.where((c) => c.startsWith('recentAudit')).length;

    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    expect(
      admin.calls.where((c) => c.startsWith('recentAudit')).length,
      before + 1,
    );
  });
}
