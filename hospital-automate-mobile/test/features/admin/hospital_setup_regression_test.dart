import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hms_mobile/core/app_scope.dart';
import 'package:hms_mobile/core/network/api_client.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/core/routing/app_router.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/admin/ui/admin_dashboard_screen.dart'
    show AdminRoutes;
import 'package:hms_mobile/features/admin/ui/hospital_setup_screen.dart';
import 'package:hms_mobile/features/auth/auth_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_repository.dart';
import 'package:hms_mobile/shared/widgets/hms_button.dart';

import '../../support/test_app.dart';

/// Regressions from the review of the hospital setup wizard, its route and
/// the hospital form's payload. All names and numbers are synthetic.
void main() {
  group('repository names the hospital explicitly', () {
    ({ApiClient api, FakeAdapter adapter}) client() {
      final adapter = FakeAdapter(
        (_) async => jsonBody(jsonEncode({'results': <Object>[]}), 200),
      );
      return (
        api: ApiClient(
          config: testConfig,
          accessToken: () async => 'token',
          // The acting hospital is 7; the requests below name 701.
          hospitalId: () => 7,
          adapter: adapter,
          log: (_) {},
        ),
        adapter: adapter,
      );
    }

    test('departments, wards and invitations send ?hospital=', () async {
      final c = client();
      final repository = ApiHospitalRepository(c.api);

      await repository.departments(hospitalId: 701);
      await repository.wards(hospitalId: 701);
      await repository.inviteStaff(
        const StaffInvite(
          name: 'Esha Nair',
          phone: '9000000099',
          role: 'Nurse',
        ),
        hospitalId: 701,
      );

      expect(
        [for (final r in c.adapter.requests) r.uri.queryParameters['hospital']],
        ['701', '701', '701'],
      );
    });

    test(
      'without a hospital id the acting hospital is used as before',
      () async {
        final c = client();
        await ApiHospitalRepository(c.api).departments();

        final request = c.adapter.requests.single;
        expect(request.uri.queryParameters.containsKey('hospital'), isFalse);
        expect(request.headers['X-Hospital-ID'], '7');
      },
    );
  });

  group('hospital payload: city and state', () {
    test('a cleared city and state are sent as empty values', () {
      final json = const HospitalDraft(
        name: 'Test Lake Hospital',
        code: 'TLH',
        phone: '9000000001',
        city: '',
        state: '',
      ).toJson();

      expect(json['city'], '');
      expect(json['state'], '');
    });

    test('a form without the fields leaves the saved values alone', () {
      final json = const HospitalDraft(
        name: 'Test Lake Hospital',
        code: 'TLH',
        phone: '9000000001',
      ).toJson();

      expect(json.containsKey('city'), isFalse);
      expect(json.containsKey('state'), isFalse);
    });

    test('the PATCH of an edit carries the cleared values', () async {
      final adapter = FakeAdapter(
        (_) async => jsonBody(jsonEncode({'id': 7, 'name': 'Test'}), 200),
      );
      final api = ApiClient(
        config: testConfig,
        accessToken: () async => 'token',
        hospitalId: () => 7,
        adapter: adapter,
        log: (_) {},
      );

      await ApiHospitalRepository(api).saveHospital(
        const HospitalDraft(
          name: 'Test General Hospital',
          code: 'TGH',
          phone: '9000000001',
          city: '',
          state: '',
        ),
        id: 7,
      );

      final request = adapter.requests.single;
      expect(request.method, 'PATCH');
      expect(request.uri.path, endsWith('/hospital/hospitals/7/'));
      final body = request.data as Map<String, Object?>;
      expect((body['city'], body['state']), ('', ''));
    });
  });

  group('/admin/setup authorisation', () {
    // Each role's module views as the server grants them
    // (backend users/role_permissions.py ROLE_MODULE_ACTIONS).
    const roleViews = {
      'Admin': allViewPermissions,
      'Hospital Manager': {
        'Dashboard.View',
        'Patients.View',
        'Appointments.View',
        'Queue.View',
        'Doctors.View',
        'Nurses.View',
        'Compounders.View',
        'Pharmacy.View',
        'Laboratory.View',
        'Billing.View',
        'Inventory.View',
        'Reports.View',
        'Emergency.View',
        'BloodBank.View',
        'IPD.View',
        'Users.View',
        'Hospitals.View',
        'Departments.View',
      },
      'Doctor': {
        'Dashboard.View',
        'Patients.View',
        'Appointments.View',
        'Queue.View',
        'Doctors.View',
        'Prescriptions.View',
        'Laboratory.View',
        'Reports.View',
        'IPD.View',
        'Emergency.View',
        'BloodBank.View',
        'AIScribe.View',
      },
      'Nurse': {
        'Dashboard.View',
        'Patients.View',
        'Appointments.View',
        'Queue.View',
        'Nurses.View',
        'Prescriptions.View',
        'IPD.View',
        'Reports.View',
        'Laboratory.View',
        'Emergency.View',
        'BloodBank.View',
      },
      'Pharmacist': {
        'Dashboard.View',
        'Pharmacy.View',
        'Prescriptions.View',
        'Compounders.View',
        'Inventory.View',
        'Reports.View',
      },
      'Receptionist': {
        'Dashboard.View',
        'Patients.View',
        'Appointments.View',
        'Queue.View',
        'Billing.View',
        'Doctors.View',
        'Reports.View',
      },
    };
    SessionState as(String role) =>
        staffSession(role: role, permissions: roleViews[role]!);

    test('Admin and Hospital Manager open it; other roles are turned back', () {
      expect(redirectFor(as('Admin'), AdminRoutes.setup), isNull);
      expect(redirectFor(as('Hospital Manager'), AdminRoutes.setup), isNull);
      for (final role in ['Doctor', 'Nurse', 'Pharmacist', 'Receptionist']) {
        expect(
          redirectFor(as(role), AdminRoutes.setup),
          '/?denied=%2Fadmin%2Fsetup',
          reason: '$role has no Users.View',
        );
      }
      expect(redirectFor(patientSession(), AdminRoutes.setup), '/');
    });

    String path(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first))
            .routerDelegate
            .currentConfiguration
            .uri
            .path;

    for (final role in ['Doctor', 'Nurse', 'Pharmacist', 'Receptionist']) {
      testWidgets('$role: a direct link to setup lands on Home', (
        tester,
      ) async {
        await pumpApp(
          tester,
          testServices(session: as(role)),
          location: AdminRoutes.setup,
        );

        expect(find.byType(HospitalSetupScreen), findsNothing);
        expect(path(tester), '/');
      });
    }

    testWidgets('Nurse: navigating to setup in code lands on Home', (
      tester,
    ) async {
      await pumpApp(tester, testServices(session: as('Nurse')));

      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go(AdminRoutes.setup);
      await tester.pumpAndSettle();

      expect(find.byType(HospitalSetupScreen), findsNothing);
      expect(path(tester), '/');
    });

    testWidgets('Patient: a direct link to setup lands on Home', (
      tester,
    ) async {
      await pumpApp(
        tester,
        testServices(session: patientSession()),
        location: AdminRoutes.setup,
      );

      expect(find.byType(HospitalSetupScreen), findsNothing);
      expect(path(tester), '/');
    });

    testWidgets('Hospital Manager opens setup by link and in code', (
      tester,
    ) async {
      await pumpApp(
        tester,
        testServices(session: as('Hospital Manager')),
        location: AdminRoutes.setup,
      );
      expect(find.byType(HospitalSetupScreen), findsOneWidget);

      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/');
      await tester.pumpAndSettle();
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .go(AdminRoutes.setup);
      await tester.pumpAndSettle();
      expect(find.byType(HospitalSetupScreen), findsOneWidget);
    });
  });

  group('setup wizard keeps its hospital', () {
    const newHospitalId = 701; // FakeHospitalRepository's first new id.
    const current = HospitalContext(
      id: 7,
      name: 'Test General Hospital',
      role: 'Admin',
      permissions: allViewPermissions,
    );
    const created = HospitalContext(
      id: newHospitalId,
      name: 'Test Lake Hospital',
      role: 'Admin',
      permissions: allViewPermissions,
    );

    late FakeHospitalRepository hospital;
    late FakeAuthRepository auth;
    late AppServices services;

    setUp(() {
      hospital =
          FakeHospitalRepository(
              departmentList: const [
                Department(id: 1, name: 'General Medicine'),
              ],
              wardList: const [Ward(id: 1, name: 'Ward A')],
            )
            ..departmentsByHospital = {newHospitalId: const []}
            ..wardsByHospital = {newHospitalId: const []};
      // The server makes the creator the new hospital's Admin.
      auth = FakeAuthRepository()
        ..contexts = const MeContexts(
          accountType: AccountType.staff,
          hospitals: [current, created],
        );
    });

    Future<void> open(WidgetTester tester, {SessionState? session}) {
      services = testServices(
        session: session ?? staffSession(),
        hospital: hospital,
        authRepository: auth,
      );
      return pumpApp(tester, services, location: AdminRoutes.setup);
    }

    Future<void> tapText(WidgetTester tester, String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.descendant(
      of: find
          .ancestor(
            of: find.textContaining(label),
            matching: find.byType(Column),
          )
          .first,
      matching: find.byType(EditableText),
    );

    Future<void> createHospital(WidgetTester tester) async {
      await tapText(tester, 'Add a new hospital instead');
      await tester.enterText(
        field('Hospital name').first,
        'Test Lake Hospital',
      );
      await tester.pump();
      await tapText(tester, 'Create hospital');
    }

    testWidgets('creating a hospital switches to it and stays on the next '
        'step; every later step names the new hospital', (tester) async {
      await open(tester);
      await createHospital(tester);

      // The switch happened and did not send the wizard back to step 1.
      expect(services.session.activeHospitalId, newHospitalId);
      expect(find.text('Department name'), findsOneWidget);
      expect(find.text('No departments yet.'), findsOneWidget);
      expect(find.textContaining('could not switch'), findsNothing);
      expect(hospital.departmentReads.last, newHospitalId);
      expect(hospital.wardReads.last, newHospitalId);

      await tester.enterText(field('Department name').first, 'Paediatrics');
      await tester.pump();
      await tapText(tester, 'Add');
      expect(hospital.savedDepartments.single.$2.name, 'Paediatrics');
      expect(hospital.departmentHospitals.single, newHospitalId);
      expect(find.text('Paediatrics'), findsWidgets);
      expect(hospital.departmentReads.last, newHospitalId);

      await tapText(tester, 'Next');
      await tester.enterText(field('Ward name').first, 'Ward C');
      await tapText(tester, 'ICU');
      await tapText(tester, 'Create ward with 4 beds');
      expect(hospital.createdWards.single.$1, newHospitalId);

      await tapText(tester, 'Next');
      await tester.enterText(field('Full name').first, 'Esha Nair');
      await tester.enterText(field('Mobile number').first, '9000000099');
      await tapText(tester, 'Send invitation');
      expect(hospital.inviteHospitals.single, newHospitalId);
      expect(find.textContaining('1 person was invited.'), findsOneWidget);

      await tapText(tester, 'Finish');
      expect(find.byType(HospitalSetupScreen), findsNothing);
      expect(services.session.activeHospitalId, newHospitalId);
    });

    testWidgets('a failed session switch is shown, the steps still name the '
        'new hospital, and Try again finishes the switch', (tester) async {
      auth.meContextsError = const ApiException(kind: ApiErrorKind.network);
      await open(tester);
      await createHospital(tester);

      expect(
        find.text('The app could not switch to Test Lake Hospital.'),
        findsOneWidget,
      );
      expect(services.session.activeHospitalId, 7);
      // Still on Departments, reading and writing the new hospital only.
      expect(find.text('Department name'), findsOneWidget);
      expect(hospital.departmentReads.last, newHospitalId);
      await tapText(tester, '4. Staff');
      await tester.enterText(field('Full name').first, 'Esha Nair');
      await tester.enterText(field('Mobile number').first, '9000000099');
      await tapText(tester, 'Send invitation');
      expect(hospital.inviteHospitals.single, newHospitalId);

      auth.meContextsError = null;
      await tapText(tester, 'Try again');

      expect(services.session.activeHospitalId, newHospitalId);
      expect(find.textContaining('could not switch'), findsNothing);
      // The wizard kept its step through the switch.
      expect(find.text('Send invitation'), findsOneWidget);
    });

    testWidgets('no membership of the new hospital: its steps are closed', (
      tester,
    ) async {
      auth.contexts = const MeContexts(
        accountType: AccountType.staff,
        hospitals: [current],
      );
      await open(tester);
      await createHospital(tester);

      expect(
        find.text('You are not a member of Test Lake Hospital'),
        findsOneWidget,
      );
      expect(services.session.activeHospitalId, 7);
      expect(find.text('Department name'), findsNothing);
      final next = tester.widget<HmsButton>(
        find.ancestor(of: find.text('Next'), matching: find.byType(HmsButton)),
      );
      expect(next.onPressed, isNull);
      expect(hospital.savedDepartments, isEmpty);
      expect(hospital.invites, isEmpty);
    });

    testWidgets('switching hospital before creating one keeps the step and '
        'reloads that hospital\'s lists', (tester) async {
      hospital.departmentsByHospital = {
        9: const [Department(id: 90, name: 'Clinic Dermatology')],
      };
      await open(
        tester,
        session: const SessionState(
          user: SessionUser(displayName: 'asha.test'),
          hospitals: [
            current,
            HospitalContext(
              id: 9,
              name: 'Test City Clinic',
              role: 'Admin',
              permissions: allViewPermissions,
            ),
          ],
          activeHospitalId: 7,
        ),
      );
      await tapText(tester, 'Next');
      expect(find.text('General Medicine'), findsWidgets);

      await services.session.selectHospital(9);
      await tester.pumpAndSettle();

      expect(find.text('Department name'), findsOneWidget);
      expect(hospital.departmentReads.last, 9);
      expect(find.text('Clinic Dermatology'), findsOneWidget);
      expect(find.text('General Medicine'), findsNothing);
    });
  });
}
