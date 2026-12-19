import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/test_app.dart';

/// Users.jsx on the phone: totals, filters, invitations and the per-person
/// role, department and access changes. All people are synthetic.
void main() {
  late FakeHospitalRepository hospital;

  setUp(() {
    hospital = FakeHospitalRepository(
      staffList: const [
        StaffMember(
          userId: 1,
          name: 'Asha Rao',
          username: 'asha.rao',
          email: 'asha@example.test',
          phone: '9000000011',
          role: 'Doctor',
          departmentId: 1,
          membershipActive: true,
        ),
        StaffMember(
          userId: 2,
          name: 'Bina Shah',
          username: 'bina.shah',
          role: 'Nurse',
          membershipActive: true,
        ),
        StaffMember(
          userId: 3,
          name: 'Chetan Das',
          username: 'chetan.das',
          role: 'Receptionist',
          membershipActive: true,
          invitePending: true,
        ),
        StaffMember(
          userId: 4,
          name: 'Dev Paul',
          username: 'dev.paul',
          role: 'Pharmacist',
        ),
      ],
      departmentList: const [
        Department(id: 1, name: 'General Medicine'),
        Department(id: 2, name: 'Paediatrics'),
      ],
    );
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    testServices(session: staffSession(), hospital: hospital),
    location: '/admin/users',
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

  /// Opens the manage sheet of the person named [name].
  Future<void> manage(WidgetTester tester, String name) async {
    final row = find.byKey(ValueKey('staff-${_idOf(name)}'));
    await tester.ensureVisible(row);
    await tester.tap(find.descendant(of: row, matching: find.text('Manage')));
    await tester.pumpAndSettle();
  }

  testWidgets('existing list stays; totals and contact details are added', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Total Staff'), findsOneWidget);
    expect(find.text('Invite Pending'), findsOneWidget);
    expect(find.textContaining('asha.rao'), findsOneWidget);
    expect(find.textContaining('asha@example.test'), findsOneWidget);
    // 4 in total, 3 active, 1 invite pending.
    expect(find.text('4'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('role and status filters narrow the list', (tester) async {
    await open(tester);

    await tapText(tester, 'All roles');
    await tapText(tester, 'Nurse');
    expect(find.text('Bina Shah'), findsOneWidget);
    expect(find.text('Asha Rao'), findsNothing);

    // Bina's row also reads "Nurse", so open the menu by its button.
    await tester.tap(
      find.descendant(
        of: find.byType(PopupMenuButton<String>),
        matching: find.text('Nurse'),
      ),
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'All roles');
    await tapText(tester, 'All status');
    await tapText(tester, 'Inactive');
    expect(find.text('Dev Paul'), findsOneWidget);
    expect(find.text('Bina Shah'), findsNothing);
  });

  testWidgets('an invitation needs a 10-digit mobile number', (tester) async {
    await open(tester);
    await tapText(tester, 'Invite staff');

    await tester.enterText(field('Full name').first, 'Esha Nair');
    await tester.enterText(field('Mobile number').first, '90000');
    await tapText(tester, 'Send invitation');

    expect(
      find.text(
        'Enter a 10-digit mobile number. The sign-in code is sent to it.',
      ),
      findsOneWidget,
    );
    expect(hospital.invites, isEmpty);
  });

  testWidgets('an invitation shows the link to share', (tester) async {
    await open(tester);
    await tapText(tester, 'Invite staff');

    await tester.enterText(field('Full name').first, 'Esha Nair');
    await tester.enterText(field('Mobile number').first, '9000000099');
    await tapText(tester, 'Send invitation');

    expect(hospital.invites.single.name, 'Esha Nair');
    expect(hospital.invites.single.role, 'Doctor');
    expect(find.text('Invitation for Esha Nair'), findsOneWidget);
    expect(find.textContaining('/staff-invite/901/token'), findsOneWidget);
    expect(find.text('Copy link'), findsOneWidget);
  });

  testWidgets('a role change is saved and announced', (tester) async {
    await open(tester);
    await manage(tester, 'Bina Shah');

    await tapText(tester, 'Pharmacist');

    expect(hospital.roleChanges.single, (2, 'Pharmacist'));
    expect(find.text('Bina Shah is now Pharmacist.'), findsOneWidget);
  });

  testWidgets('a department change is saved', (tester) async {
    await open(tester);
    await manage(tester, 'Bina Shah');

    await tapText(tester, 'Paediatrics');

    expect(hospital.departmentChanges.single, (2, 2));
    expect(find.text('Bina Shah now works in Paediatrics.'), findsOneWidget);
  });

  testWidgets('removing access asks first', (tester) async {
    await open(tester);
    await manage(tester, 'Asha Rao');

    await tapText(tester, 'Remove access');
    expect(
      find.text("Remove Asha Rao's access to this hospital?"),
      findsOneWidget,
    );
    await tapText(tester, 'Remove access');

    expect(hospital.accessChanges.single, (1, false));
    expect(find.text("Asha Rao's access was removed."), findsOneWidget);
  });

  testWidgets('a pending invite gets a new link', (tester) async {
    await open(tester);
    await manage(tester, 'Chetan Das');

    await tapText(tester, 'New link');

    expect(hospital.resentInvites, [3]);
    expect(find.text('Invitation for Chetan Das'), findsOneWidget);
  });

  testWidgets('a refused change shows the server\'s reason', (tester) async {
    hospital.writeError = const ApiException(
      kind: ApiErrorKind.forbidden,
      statusCode: 403,
      serverMessage: 'Only an Admin can grant the Admin role.',
    );
    await open(tester);
    await manage(tester, 'Bina Shah');

    await tapText(tester, 'Admin');

    expect(
      find.text('Only an Admin can grant the Admin role.'),
      findsOneWidget,
    );
  });
}

int _idOf(String name) => switch (name) {
  'Asha Rao' => 1,
  'Bina Shah' => 2,
  'Chetan Das' => 3,
  _ => 4,
};
