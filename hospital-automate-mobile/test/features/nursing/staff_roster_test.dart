import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/nursing/data/staff_roster.dart';

import '../../support/test_app.dart';

// The nurse list at /nurses for roles other than Nurse, and /compounter
// (web Nurses "Add Nurse" and the Compounder list). Synthetic data only.

const asha = RosterMember(
  id: 1,
  name: 'Synthetic Nurse Asha',
  department: 'ICU',
  shift: 'Night',
  qualification: 'GNM',
  phone: '9000000101',
  status: 'On Duty',
);
const bela = RosterMember(
  id: 2,
  name: 'Synthetic Nurse Bela',
  department: 'Pediatrics',
  shift: 'Morning',
  status: 'Off Duty',
);

Future<FakeRosterRepository> openRoster(
  WidgetTester tester, {
  String role = 'Admin',
  String location = '/nurses',
  Size size = phoneSize,
}) async {
  final repo = FakeRosterRepository(
    nurseRows: const [asha, bela],
    compounderRows: const [
      RosterMember(
        id: 5,
        name: 'Synthetic Compounder',
        phone: '9000000105',
        status: 'On Duty',
      ),
    ],
  );
  await pumpApp(
    tester,
    testServices(
      session: staffSession(role: role),
      roster: repo,
    ),
    size: size,
    location: location,
  );
  return repo;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an Admin sees the hospital\'s nurses and can search them', (
    tester,
  ) async {
    await openRoster(tester);

    expect(find.text('Synthetic Nurse Asha'), findsOneWidget);
    expect(find.text('ICU · Night · GNM'), findsOneWidget);
    expect(find.text('On duty: 1 of 2'), findsOneWidget);

    await typeInto(tester, 'roster-search', 'pediatrics');
    expect(find.text('Synthetic Nurse Bela'), findsOneWidget);
    expect(find.text('Synthetic Nurse Asha'), findsNothing);
  });

  testWidgets('an Admin adds a nurse; the name is required', (tester) async {
    final repo = await openRoster(tester);

    await tapVisible(tester, find.byKey(const ValueKey('roster-add')));
    expect(find.text('Add Nurse'), findsWidgets);
    await tapVisible(tester, find.byKey(const ValueKey('nurse-save')));
    expect(find.text('Enter the nurse\'s name.'), findsOneWidget);
    expect(repo.added, isEmpty);

    await typeInto(tester, 'nurse-name', 'Synthetic Nurse Chaya');
    await typeInto(tester, 'nurse-phone', '9000000103');
    await tapVisible(tester, find.byKey(const ValueKey('nurse-shift')));
    await tester.tap(find.text('Evening').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('nurse-save')));

    final sent = repo.added.single;
    expect(sent.hospital, 7);
    expect(sent.draft.toJson(7), containsPair('shift', 'Evening'));
    expect(sent.draft.toJson(7), containsPair('qualification', 'GNM'));
    expect(find.text('Nurse added.'), findsOneWidget);
    expect(find.text('Synthetic Nurse Chaya'), findsOneWidget);
  });

  testWidgets('other roles see the list without Add Nurse', (tester) async {
    await openRoster(tester, role: 'Receptionist');

    expect(find.text('Synthetic Nurse Asha'), findsOneWidget);
    expect(find.byKey(const ValueKey('roster-add')), findsNothing);
  });

  testWidgets('/compounter lists the hospital\'s compounders', (tester) async {
    await openRoster(tester, location: '/compounter');

    expect(find.text('Synthetic Compounder'), findsOneWidget);
    expect(find.byKey(const ValueKey('roster-add')), findsNothing);
  });

  testWidgets('the list and form lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openRoster(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('roster-add')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
