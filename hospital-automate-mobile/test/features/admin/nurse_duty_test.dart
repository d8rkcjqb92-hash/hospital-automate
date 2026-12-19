import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// NurseDuty.jsx on the phone: the day's ward roster, assigning a duty and
/// cancelling or restoring one. All names are synthetic.
void main() {
  late FakeAdminRepository admin;
  late FakeHospitalRepository hospital;

  String today() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  setUp(() {
    admin = FakeAdminRepository()
      ..nurseList = const [
        NurseOption(id: 1, name: 'Nurse Kiran', linked: true),
        NurseOption(id: 2, name: 'Nurse Meena', linked: false),
      ]
      ..dutyList = const [
        WardDuty(
          id: 10,
          nurseName: 'Nurse Kiran',
          wardName: 'Ward A',
          shift: 'Morning',
          isActive: true,
        ),
        WardDuty(
          id: 11,
          nurseName: 'Nurse Kiran',
          wardName: 'Ward B',
          shift: 'Night',
          isActive: false,
        ),
      ];
    hospital = FakeHospitalRepository(
      wardList: const [
        Ward(id: 1, name: 'Ward A'),
        Ward(id: 2, name: 'Ward B'),
      ],
    );
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    testServices(session: staffSession(), hospital: hospital, admin: admin),
    location: '/admin/nurse-duty',
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// The form's choice chip (the roster below shows the same names).
  Future<void> tapChip(WidgetTester tester, String text) async {
    final chip = find.widgetWithText(ChoiceChip, text);
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  Finder inDuty(int id, Finder finder) =>
      find.descendant(of: find.byKey(ValueKey('duty-$id')), matching: finder);

  testWidgets('today\'s roster with status, and unlinked nurses named', (
    tester,
  ) async {
    await open(tester);

    expect(admin.dutyDays, [today()]);
    expect(find.text('Duty on ${today()}'), findsOneWidget);
    expect(inDuty(10, find.text('On duty')), findsOneWidget);
    expect(inDuty(11, find.text('Cancelled')), findsOneWidget);
    expect(find.textContaining('Nurse Meena'), findsWidgets);
    expect(find.textContaining('Not linked to a staff login'), findsOneWidget);
  });

  testWidgets('a duty needs a nurse and a ward, then is assigned', (
    tester,
  ) async {
    await open(tester);

    await tapText(tester, 'Assign');
    expect(admin.assignedDuties, isEmpty, reason: 'nothing chosen yet');

    await tapChip(tester, 'Nurse Kiran');
    await tapChip(tester, 'Ward B');
    await tapChip(tester, 'Night');
    await tapText(tester, 'Assign');

    expect(admin.assignedDuties.single, (1, 2, 'Night', today()));
    expect(find.text('Duty assigned.'), findsOneWidget);
  });

  testWidgets('a duty is cancelled and restored', (tester) async {
    await open(tester);

    final cancel = inDuty(10, find.text('Cancel'));
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    final restore = inDuty(11, find.text('Restore'));
    await tester.ensureVisible(restore);
    await tester.tap(restore);
    await tester.pumpAndSettle();

    expect(admin.dutyChanges, [(10, false), (11, true)]);
  });

  testWidgets('a refused assignment shows the server\'s reason', (
    tester,
  ) async {
    admin.dutyWriteError = const ApiException(
      kind: ApiErrorKind.validation,
      statusCode: 400,
      serverMessage: 'This nurse already has a duty on this shift.',
    );
    await open(tester);

    await tapChip(tester, 'Nurse Kiran');
    await tapChip(tester, 'Ward A');
    await tapText(tester, 'Assign');

    expect(
      find.text('This nurse already has a duty on this shift.'),
      findsOneWidget,
    );
  });
}
