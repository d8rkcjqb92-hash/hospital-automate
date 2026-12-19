import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// EmergencyAccess.jsx on the phone: clinicians open time-limited access,
/// reviewers sign it off. All names are synthetic.
void main() {
  late FakeAdminRepository admin;

  final grant = BreakGlassGrant.fromJson({
    'id': 5,
    'created_at': '2026-11-25T08:00:00Z',
    'expires_at': '2026-11-25T09:00:00Z',
    'username': 'demo.doctor1',
    'patient': 12,
    'patient_name': 'Test Patient One',
    'patient_uhid': 'DCH-2026-000012',
    'reason': 'Unconscious patient brought in, needs allergy history now',
    'is_active': true,
  });

  setUp(() => admin = FakeAdminRepository()..grantList = [grant]);

  Future<void> open(WidgetTester tester, String role) => pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      admin: admin,
    ),
    location: '/emergency-access',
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

  testWidgets('a doctor opens access with a patient number and a reason', (
    tester,
  ) async {
    await open(tester, 'Doctor');

    await tester.enterText(field('Patient number').first, 'abc');
    await tapText(tester, 'Open access');
    expect(
      find.text('Enter the patient number, for example P012.'),
      findsOneWidget,
    );

    await tester.enterText(field('Patient number').first, 'P012');
    await tester.enterText(field('Reason').first, 'Too short');
    await tapText(tester, 'Open access');
    expect(
      find.text('Describe the emergency in at least 20 characters.'),
      findsOneWidget,
    );

    await tester.enterText(
      field('Reason').first,
      'Unconscious patient, needs allergy history now',
    );
    await tapText(tester, 'Open access');
    expect(admin.openedGrants.single, (
      7,
      12,
      'Unconscious patient, needs allergy history now',
    ));
  });

  testWidgets('a doctor sees their grants and can end one', (tester) async {
    await open(tester, 'Doctor');

    expect(find.text('Your emergency access'), findsOneWidget);
    expect(find.textContaining('DCH-2026-000012'), findsOneWidget);
    expect(find.text('Awaiting review'), findsOneWidget);
    await tapText(tester, 'End now');
    expect(admin.endedGrants, [5]);
  });

  testWidgets('an admin reviews grants awaiting review', (tester) async {
    await open(tester, 'Admin');

    expect(admin.grantQueries.first, isTrue);
    expect(find.text('Open emergency access'), findsNothing);
    expect(find.textContaining('demo.doctor1'), findsOneWidget);

    await tapText(tester, 'Review');
    await tester.enterText(find.byType(EditableText).last, 'Checked with ER');
    await tapText(tester, 'Sign off');
    expect(admin.reviewedGrants.single, (5, 'Checked with ER'));

    await tapText(tester, 'All');
    expect(admin.grantQueries.last, isFalse);
  });

  testWidgets('other roles are told it is not for them', (tester) async {
    await open(tester, 'Receptionist');

    expect(find.text('Not available for your role'), findsOneWidget);
    expect(admin.grantQueries, isEmpty);
  });
}
