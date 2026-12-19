import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/emergency/data/emergency_models.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/test_app.dart';

/// Departments.jsx on the phone: totals, search, status filter, add, edit
/// and the status toggle. All names are synthetic.
void main() {
  late FakeHospitalRepository hospital;

  setUp(() {
    hospital =
        FakeHospitalRepository(
            departmentList: const [
              Department(
                id: 1,
                name: 'Cardiology',
                code: 'CARD',
                headName: 'Dr Rohan',
                headId: 11,
                doctors: 3,
              ),
              Department(
                id: 2,
                name: 'Orthopaedics',
                code: 'ORTH',
                doctors: 2,
                isActive: false,
              ),
            ],
          )
          ..doctorList = const [
            DoctorOption(id: 11, name: 'Dr Rohan'),
            DoctorOption(id: 12, name: 'Dr Meera'),
          ];
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    testServices(session: staffSession(), hospital: hospital),
    location: '/admin/departments',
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

  Finder inCard(int id, Finder finder) =>
      find.descendant(of: find.byKey(ValueKey('dept-$id')), matching: finder);

  testWidgets('existing cards stay; totals are added', (tester) async {
    await open(tester);

    expect(find.byKey(const ValueKey('dept-1')), findsOneWidget);
    expect(find.text('Total Departments'), findsOneWidget);
    expect(find.text('Doctors Assigned'), findsOneWidget);
    // 2 departments, 1 active, 5 doctors.
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('search and status filter narrow the list', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(EditableText).first, 'orth');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('dept-1')), findsNothing);
    expect(find.byKey(const ValueKey('dept-2')), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '');
    await tapText(tester, 'All Status');
    await tapText(tester, 'Active');
    expect(find.byKey(const ValueKey('dept-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('dept-2')), findsNothing);
  });

  testWidgets('a new department is saved with code upper-cased', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Add department');

    await tester.enterText(field('Department Name').first, 'Neurology');
    await tester.enterText(field('Code').first, 'neu');
    await tapText(tester, 'Dr Meera');
    await tapText(tester, 'Add Department');

    final (id, draft) = hospital.savedDepartments.single;
    expect(id, isNull);
    expect(draft.name, 'Neurology');
    expect(draft.code, 'NEU');
    expect(draft.headId, 12);
    expect(draft.isActive, isTrue);
    expect(find.text('Neurology'), findsOneWidget);
  });

  testWidgets('a name is required', (tester) async {
    await open(tester);
    await tapText(tester, 'Add department');

    await tapText(tester, 'Add Department');

    expect(find.text('Please enter department name'), findsOneWidget);
    expect(hospital.savedDepartments, isEmpty);
  });

  testWidgets('Edit opens the department filled in and updates it', (
    tester,
  ) async {
    await open(tester);
    final edit = inCard(1, find.text('Edit'));
    await tester.ensureVisible(edit);
    await tester.tap(edit);
    await tester.pumpAndSettle();

    expect(find.text('Edit Department'), findsOneWidget);
    await tester.enterText(field('Description').first, 'Heart clinic');
    await tapText(tester, 'Update Department');

    final (id, draft) = hospital.savedDepartments.single;
    expect(id, 1);
    expect(draft.name, 'Cardiology');
    expect(draft.headId, 11);
    expect(draft.description, 'Heart clinic');
  });

  testWidgets('tapping the status turns a department off and on', (
    tester,
  ) async {
    await open(tester);
    final badge = inCard(1, find.text('Active'));
    await tester.ensureVisible(badge);
    await tester.tap(badge);
    await tester.pumpAndSettle();

    expect(hospital.departmentStatusChanges.single, (1, false));
  });

  testWidgets('a refused save shows the server\'s reason', (tester) async {
    hospital.writeError = const ApiException(
      kind: ApiErrorKind.forbidden,
      statusCode: 403,
      serverMessage: 'Only this hospital\'s Admin or Manager can change it.',
    );
    await open(tester);
    await tapText(tester, 'Add department');
    await tester.enterText(field('Department Name').first, 'Neurology');
    await tapText(tester, 'Add Department');

    expect(
      find.text('Only this hospital\'s Admin or Manager can change it.'),
      findsOneWidget,
    );
  });
}
