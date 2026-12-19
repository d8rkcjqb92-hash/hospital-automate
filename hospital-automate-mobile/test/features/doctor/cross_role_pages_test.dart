import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/features/pharmacy/ui/pharmacy_screen.dart';

import '../../support/role_permissions.dart';
import '../../support/test_app.dart';

// Web parity: every role the server admits to a module gets the module's
// page (the web serves one page to all), with only the actions its
// permissions allow. Synthetic data only.

const _visits = [
  Visit(
    id: 5,
    status: Visit.waiting,
    queueStatus: 'Called',
    patientId: 2,
    patientName: 'Synthetic Patient Two',
    doctorId: 3,
    doctorName: 'Dr Test Doctor',
    hospitalId: 7,
    visitType: 'OPD',
  ),
  Visit(
    id: 6,
    status: Visit.completed,
    patientId: 4,
    patientName: 'Synthetic Patient Four',
    doctorId: 8,
    doctorName: 'Dr Other Doctor',
    hospitalId: 7,
    visitType: 'OPD',
  ),
];

SessionState _as(String role, Set<String> permissions) =>
    staffSession(role: role, permissions: permissions);

Future<void> _open(
  WidgetTester tester,
  String location,
  SessionState session, {
  FakeDoctorRepository? doctor,
}) => pumpApp(
  tester,
  testServices(
    session: session,
    // Admin and the others hold no doctor profile at the hospital.
    doctor: doctor ?? FakeDoctorRepository(profile: null, visitRows: _visits),
  ),
  location: location,
);

final _placeholder = find.textContaining('not in the mobile app');

void main() {
  final admin = _as('Admin', adminPermissions);
  final manager = _as('Hospital Manager', hospitalManagerPermissions);
  final nurse = _as('Nurse', nursePermissions);

  group('consultation for the Admin', () {
    testWidgets('lists the hospital visits with number, doctor and status', (
      tester,
    ) async {
      await _open(tester, '/consultation', admin);

      expect(_placeholder, findsNothing);
      expect(
        find.text(
          'Visits at this hospital. Open one to see its vitals, notes, '
          'diagnoses, prescriptions and orders.',
        ),
        findsOneWidget,
      );
      expect(find.text('Synthetic Patient Two'), findsOneWidget);
      expect(find.textContaining('#5 · OPD'), findsOneWidget);
      expect(find.text('Dr Test Doctor'), findsOneWidget);
      // A waiting visit whose patient was called shows the queue's word.
      expect(find.text('Called'), findsOneWidget);
      expect(find.text('2 at this hospital'), findsOneWidget);
    });

    testWidgets('searches by patient, visit number or doctor', (tester) async {
      await _open(tester, '/consultation', admin);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('Synthetic Patient Four'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('visit-search')), '#6');
      await tester.pumpAndSettle();
      expect(find.text('Synthetic Patient Four'), findsOneWidget);
      expect(find.text('Synthetic Patient Two'), findsNothing);

      await tester.enterText(find.byKey(const Key('visit-search')), 'test doc');
      await tester.pumpAndSettle();
      expect(find.text('Synthetic Patient Two'), findsOneWidget);
      expect(find.text('Synthetic Patient Four'), findsNothing);

      await tester.enterText(find.byKey(const Key('visit-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No visit matches'), findsOneWidget);
    });

    testWidgets('opens a visit read-only', (tester) async {
      await _open(tester, '/consultation/5', admin);

      expect(_placeholder, findsNothing);
      expect(find.text('Synthetic Patient Two'), findsWidgets);
      // Only the visit's own doctor admits, uses the scribe or writes.
      expect(find.byKey(const Key('admit-patient')), findsNothing);
      expect(find.byKey(const Key('open-ai-scribe')), findsNothing);
    });
  });

  testWidgets('the Admin reads prescriptions and cannot write one', (
    tester,
  ) async {
    await _open(tester, '/prescription', admin);

    expect(_placeholder, findsNothing);
    expect(
      find.text(
        'Prescriptions at this hospital. Doctors write them in a consultation.',
      ),
      findsOneWidget,
    );
    expect(find.text('Write in a consultation'), findsNothing);
  });

  testWidgets('the Admin gets no "Write prescription" on Doctors', (
    tester,
  ) async {
    await _open(tester, '/doctors', admin);
    expect(_placeholder, findsNothing);
    expect(find.text('Write prescription'), findsNothing);
  });

  testWidgets('the Admin opens AI scribe', (tester) async {
    await _open(tester, '/ai-scribe', admin);
    expect(_placeholder, findsNothing);
  });

  testWidgets('the Admin gets the pharmacy desk with its queue', (
    tester,
  ) async {
    await _open(tester, '/pharmacy', admin);
    expect(_placeholder, findsNothing);
    expect(find.text('To dispense'), findsWidgets);
  });

  testWidgets('a manager gets stock and sales but no prescription queue', (
    tester,
  ) async {
    // The server refuses prescriptions to the Hospital Manager.
    await _open(tester, '/pharmacy', manager);
    expect(_placeholder, findsNothing);
    expect(find.text('To dispense'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SegmentedButton<PharmacyView>),
        matching: find.text('Prescriptions'),
      ),
      findsNothing,
    );
    expect(find.text('Medicines'), findsWidgets);
  });

  group('front desk pages for other roles', () {
    testWidgets('the Admin runs the desk queue', (tester) async {
      await _open(tester, '/queue', admin);
      expect(_placeholder, findsNothing);
      expect(find.textContaining('Tokens and consultation flow'), findsOne);
    });

    testWidgets('a Hospital Manager sees the queue without moves', (
      tester,
    ) async {
      await _open(tester, '/queue', manager);
      expect(_placeholder, findsNothing);
      expect(find.textContaining('Tokens and consultation flow'), findsNothing);
      expect(find.textContaining("Today's queue at this hospital"), findsOne);
    });

    testWidgets('a nurse runs the desk queue', (tester) async {
      await _open(tester, '/queue', nurse);
      expect(find.textContaining('Tokens and consultation flow'), findsOne);
    });

    testWidgets('the Admin books appointments; a nurse only reads them', (
      tester,
    ) async {
      await _open(tester, '/appointments', admin);
      expect(_placeholder, findsNothing);
      expect(find.text('New appointment'), findsOneWidget);

      await _open(tester, '/appointments', nurse);
      expect(_placeholder, findsNothing);
      expect(find.text('New appointment'), findsNothing);
    });

    testWidgets('the Admin registers patients; a manager only finds them', (
      tester,
    ) async {
      await _open(tester, '/patients', admin);
      expect(_placeholder, findsNothing);
      expect(find.byKey(const Key('reception-name')), findsOneWidget);

      await _open(tester, '/patients', manager);
      expect(_placeholder, findsNothing);
      expect(find.byKey(const Key('reception-search')), findsOneWidget);
      expect(find.byKey(const Key('reception-name')), findsNothing);
    });
  });
}
