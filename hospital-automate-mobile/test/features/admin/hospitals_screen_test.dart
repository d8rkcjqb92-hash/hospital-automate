import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/hospital/data/hospital_models.dart';

import '../../support/test_app.dart';

/// Hospitals.jsx on the phone: the list with totals, search, filters, add,
/// edit, status toggle and delete, below the existing overview. Synthetic.
void main() {
  late FakeHospitalRepository hospital;

  setUp(() {
    hospital =
        FakeHospitalRepository(
            info: const {
              7: HospitalInfo(
                id: 7,
                name: 'Test General Hospital',
                departments: 3,
              ),
            },
          )
          ..hospitalList = const [
            HospitalInfo(
              id: 7,
              name: 'Test General Hospital',
              code: 'TGH',
              type: 'Government',
              address: 'Station Road',
              phone: '9000000070',
              departments: 3,
              doctors: 5,
              nurses: 8,
            ),
            HospitalInfo(
              id: 9,
              name: 'Test City Clinic',
              code: 'TCC',
              type: 'Private',
              address: 'Lake View',
              isActive: false,
            ),
          ];
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    testServices(session: staffSession(), hospital: hospital),
    location: '/admin/hospitals',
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

  Finder inRow(int id, Finder finder) => find.descendant(
    of: find.byKey(ValueKey('hosp-row-$id')),
    matching: finder,
  );

  Future<void> tapInRow(WidgetTester tester, int id, String text) async {
    final target = inRow(id, find.text(text));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String name = 'Test Lake Hospital',
    String code = 'TLH',
    String phone = '9000000099',
  }) async {
    await tester.enterText(field('Hospital Name').first, name);
    await tester.enterText(field('Hospital Code').first, code);
    await tester.enterText(field('Contact Number').first, phone);
  }

  testWidgets('the overview stays; the list and totals are added', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Test General Hospital'), findsWidgets);
    await tester.ensureVisible(find.text('Total Hospitals'));
    expect(find.text('Total Hospitals'), findsOneWidget);
    expect(find.text('Active Hospitals'), findsOneWidget);
    expect(find.byKey(const ValueKey('hosp-row-9')), findsOneWidget);
  });

  testWidgets('search and type filter narrow the list', (tester) async {
    await open(tester);

    final search = find.byKey(const ValueKey('hosp-search'));
    await tester.ensureVisible(search);
    await tester.enterText(
      find.descendant(of: search, matching: find.byType(EditableText)),
      'lake',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hosp-row-7')), findsNothing);
    expect(find.byKey(const ValueKey('hosp-row-9')), findsOneWidget);

    await tester.enterText(
      find.descendant(of: search, matching: find.byType(EditableText)),
      '',
    );
    await tapText(tester, 'All Types');
    await tapText(tester, 'Government');
    expect(find.byKey(const ValueKey('hosp-row-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('hosp-row-9')), findsNothing);
  });

  testWidgets('the form checks name, code and a 10-digit phone', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Add hospital');

    await tapText(tester, 'Add Hospital');
    expect(find.text('Please enter hospital name'), findsOneWidget);

    await fillForm(tester, code: '');
    await tapText(tester, 'Add Hospital');
    expect(find.text('Please enter hospital code'), findsOneWidget);

    await fillForm(tester, phone: '12345');
    await tapText(tester, 'Add Hospital');
    expect(
      find.text('Please enter valid 10 digit phone number'),
      findsOneWidget,
    );
    expect(hospital.savedHospitals, isEmpty);
  });

  testWidgets('a new hospital is saved with the UHID prefix upper-cased', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Add hospital');

    await fillForm(tester);
    await tester.enterText(field('UHID prefix').first, 'tlh');
    await tapText(tester, 'Add Hospital');

    final (id, draft) = hospital.savedHospitals.single;
    expect(id, isNull);
    expect(draft.name, 'Test Lake Hospital');
    expect(draft.uhidPrefix, 'TLH');
    expect(draft.type, 'Private');
    expect(draft.isActive, isTrue);
  });

  testWidgets('Edit opens the hospital filled in', (tester) async {
    await open(tester);
    await tapInRow(tester, 7, 'Edit');

    expect(find.text('Edit Hospital'), findsOneWidget);
    await tapText(tester, 'Update Hospital');

    final (id, draft) = hospital.savedHospitals.single;
    expect(id, 7);
    expect(draft.code, 'TGH');
    expect(draft.type, 'Government');
  });

  testWidgets('the status badge turns a hospital on and off', (tester) async {
    await open(tester);
    await tapInRow(tester, 9, 'Inactive');

    expect(hospital.hospitalStatusChanges.single, (9, true));
  });

  testWidgets('Delete asks first', (tester) async {
    await open(tester);
    await tapInRow(tester, 9, 'Delete');

    expect(
      find.text('Are you sure you want to delete this hospital?'),
      findsOneWidget,
    );
    await tapText(tester, 'Delete');

    expect(hospital.deletedHospitals, [9]);
  });

  testWidgets('a refused save shows the server\'s reason', (tester) async {
    hospital.writeError = const ApiException(
      kind: ApiErrorKind.forbidden,
      statusCode: 403,
      serverMessage: 'Only a platform administrator can create hospitals.',
    );
    await open(tester);
    await tapText(tester, 'Add hospital');
    await fillForm(tester);
    await tapText(tester, 'Add Hospital');

    expect(
      find.text('Only a platform administrator can create hospitals.'),
      findsOneWidget,
    );
  });
}
