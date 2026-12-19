import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// Roles.jsx and Permissions.jsx on the phone. All people are synthetic.
void main() {
  late FakeAdminRepository admin;
  late FakeHospitalRepository hospital;

  setUp(() {
    admin = FakeAdminRepository();
    hospital = FakeHospitalRepository(
      staffList: const [
        StaffMember(
          userId: 1,
          name: 'A',
          role: 'Doctor',
          membershipActive: true,
        ),
        StaffMember(
          userId: 2,
          name: 'B',
          role: 'Doctor',
          membershipActive: true,
        ),
        StaffMember(userId: 3, name: 'C', role: 'Doctor'),
        StaffMember(
          userId: 4,
          name: 'D',
          role: 'Nurse',
          membershipActive: true,
        ),
      ],
    );
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    String role = 'Admin',
  }) => pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      hospital: hospital,
      admin: admin,
    ),
    location: location,
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  group('Roles', () {
    testWidgets('every role with its purpose and active count', (tester) async {
      await open(tester, '/admin/roles');

      expect(find.text('Roles'), findsWidgets);
      expect(
        find.text(
          'Consultations, diagnoses, prescriptions, orders, AI notes, discharge summaries',
        ),
        findsOneWidget,
      );
      // Two active doctors (the third has no access), one nurse.
      expect(find.text('2 active'), findsOneWidget);
      expect(find.text('1 active'), findsOneWidget);
      expect(find.text('Radiology Staff'), findsWidgets);
    });

    testWidgets('the access matrix lists modules with R and RW', (
      tester,
    ) async {
      await open(tester, '/admin/roles');

      final audit = find.text('Audit Log');
      await tester.scrollUntilVisible(
        audit,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(audit, findsOneWidget);
      expect(find.text('Access Matrix'), findsOneWidget);
      expect(find.text('RW'), findsWidgets);
      expect(find.text('R'), findsWidgets);
    });

    testWidgets('counts that cannot load are flagged', (tester) async {
      hospital.staffError = const ApiException(
        kind: ApiErrorKind.server,
        statusCode: 500,
      );
      await open(tester, '/admin/roles');

      expect(find.text('Staff counts unavailable.'), findsOneWidget);
      expect(find.text('0 active'), findsWidgets);
    });
  });

  group('Permissions', () {
    testWidgets('Admin sees full access for the Admin role', (tester) async {
      await open(tester, '/admin/permissions');

      expect(find.text('Roles are built in'), findsOneWidget);
      expect(
        find.text('Admin has full access to every module of their hospital.'),
        findsOneWidget,
      );
      expect(find.text('At this hospital'), findsNothing);
    });

    testWidgets('another role lists only its modules, with hospital settings', (
      tester,
    ) async {
      await open(tester, '/admin/permissions');

      await tapText(tester, 'Nurse');

      expect(find.byKey(const ValueKey('perm-Nurses')), findsOneWidget);
      expect(find.byKey(const ValueKey('perm-Billing')), findsNothing);
      expect(
        find.text('Modules not listed are not available to Nurse.'),
        findsOneWidget,
      );
      // Dashboard cannot be narrowed; Patients can.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('perm-Dashboard')),
          matching: find.text('Built-in'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('perm-Patients')),
          matching: find.byType(PopupMenuButton<String>),
        ),
        findsOneWidget,
      );
    });

    testWidgets('making a module view only saves a restriction', (
      tester,
    ) async {
      await open(tester, '/admin/permissions');
      await tapText(tester, 'Nurse');

      final row = find.byKey(const ValueKey('perm-Patients'));
      await tester.ensureVisible(row);
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byType(PopupMenuButton<String>),
        ),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'View only');

      expect(admin.createdRestrictions.single, ('Nurse', 'Patients', 'view'));
      expect(find.text('Saved for Nurse: Patients.'), findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('View only')),
        findsOneWidget,
      );
      // Edit is no longer allowed for Patients.
      expect(
        find.descendant(
          of: row,
          matching: find.byWidgetPredicate(
            (w) => w is Icon && w.semanticLabel == 'Allowed',
          ),
        ),
        findsOneWidget,
        reason: 'only View stays allowed',
      );
    });

    testWidgets('back to Built-in removes the restriction', (tester) async {
      admin.restrictionList = const [
        RoleRestriction(id: 7, role: 'Nurse', module: 'Queue', access: 'none'),
      ];
      await open(tester, '/admin/permissions');
      await tapText(tester, 'Nurse');

      final row = find.byKey(const ValueKey('perm-Queue'));
      await tester.ensureVisible(row);
      expect(
        find.descendant(of: row, matching: find.text('No access')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byType(PopupMenuButton<String>),
        ),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'Built-in');

      expect(admin.removedRestrictions, [7]);
    });

    testWidgets('a manager may look but not restrict', (tester) async {
      await open(tester, '/admin/permissions', role: 'Hospital Manager');

      expect(
        find.textContaining('They cannot be edited here.'),
        findsOneWidget,
      );
      await tapText(tester, 'Nurse');
      expect(find.text('At this hospital'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('perm-Patients')),
          matching: find.byType(PopupMenuButton<String>),
        ),
        findsNothing,
      );
    });
  });
}
