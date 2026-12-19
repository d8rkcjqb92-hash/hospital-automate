import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/auth/auth_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/test_app.dart';

/// HospitalSetup.jsx on the phone: the four steps (hospital, departments,
/// wards and beds, staff). All names are synthetic.
void main() {
  late FakeHospitalRepository hospital;

  setUp(() {
    hospital = FakeHospitalRepository(
      departmentList: const [Department(id: 1, name: 'General Medicine')],
      wardList: const [Ward(id: 1, name: 'Ward A')],
    );
  });

  Future<void> open(WidgetTester tester, {String role = 'Admin'}) => pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      hospital: hospital,
      // As the server does, the creator of a hospital becomes its Admin, so
      // the session reload after "Create hospital" finds the new one (701).
      authRepository: FakeAuthRepository()
        ..contexts = const MeContexts(
          accountType: AccountType.staff,
          hospitals: [
            HospitalContext(
              id: 7,
              name: 'Test General Hospital',
              role: 'Admin',
              permissions: allViewPermissions,
            ),
            HospitalContext(
              id: 701,
              name: 'Test Lake Hospital',
              role: 'Admin',
              permissions: allViewPermissions,
            ),
          ],
        ),
    ),
    location: '/admin/setup',
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.textContaining(label), matching: find.byType(Column))
        .first,
    matching: find.byType(EditableText),
  );

  testWidgets('continues with the current hospital and adds a department', (
    tester,
  ) async {
    await open(tester);

    expect(
      find.textContaining('Setting up Test General Hospital'),
      findsOneWidget,
    );
    await tapText(tester, 'Next');
    expect(find.text('General Medicine'), findsWidgets);

    await tester.enterText(field('Department name').first, 'Paediatrics');
    await tester.pump(); // Add turns on once there is a name.
    await tapText(tester, 'Add');

    // A new department: no id yet.
    final (id, draft) = hospital.savedDepartments.single;
    expect(id, isNull);
    expect(draft.name, 'Paediatrics');
  });

  testWidgets('a ward is created with its rooms and beds', (tester) async {
    await open(tester);
    await tapText(tester, '3. Wards & beds');

    await tester.enterText(field('Ward name').first, 'Ward C');
    await tapText(tester, 'ICU');
    await tapText(tester, 'Add room');
    await tapText(tester, 'Create ward with 8 beds');

    final (hospitalId, draft) = hospital.createdWards.single;
    expect(hospitalId, 7);
    expect(draft.wardType, 'ICU');
    expect(
      [for (final r in draft.rooms) (r.number, r.beds)],
      [('101', 4), ('102', 4)],
    );
    expect(
      find.text('Ward C was created with 2 rooms and 8 beds.'),
      findsOneWidget,
    );
  });

  testWidgets('a new hospital needs a name and a 10-digit phone if given', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Add a new hospital instead');

    await tester.enterText(field('Hospital name').first, 'Test Lake Hospital');
    await tester.enterText(field('Phone').first, '12345');
    await tapText(tester, 'Create hospital');
    expect(
      find.text('Enter a 10-digit phone number, or leave it empty.'),
      findsOneWidget,
    );

    await tester.enterText(field('Phone').first, '');
    await tapText(tester, 'Trust');
    await tapText(tester, 'Create hospital');

    final (id, draft) = hospital.savedHospitals.single;
    expect(id, isNull);
    expect(draft.name, 'Test Lake Hospital');
    expect(draft.type, 'Trust');
    // Moves on to departments.
    expect(find.text('Department name'), findsOneWidget);
  });

  testWidgets('only an Admin may add a hospital', (tester) async {
    await open(tester, role: 'Hospital Manager');

    expect(find.text('Add a new hospital instead'), findsNothing);
  });

  testWidgets('the staff step invites and points to Users', (tester) async {
    await open(tester);
    await tapText(tester, '4. Staff');

    await tester.enterText(field('Full name').first, 'Esha Nair');
    await tester.enterText(field('Mobile number').first, '9000000099');
    await tapText(tester, 'Send invitation');

    expect(hospital.invites.single.name, 'Esha Nair');
    expect(find.textContaining('1 person was invited.'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
  });
}
