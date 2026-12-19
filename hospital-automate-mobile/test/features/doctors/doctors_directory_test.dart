import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/doctors/data/directory_repository.dart';

import '../../support/test_app.dart';

// /doctors, web parity (src/pages/Doctors.jsx). Synthetic data only.

const rao = DirectoryDoctor(
  id: 21,
  name: 'Dr Synthetic Rao',
  specialization: 'Cardiology',
  phone: '9000000021',
  experience: '8 years',
  availability: 'Mon–Sat, 10:00–14:00',
);
const iyer = DirectoryDoctor(
  id: 22,
  name: 'Dr Synthetic Iyer',
  specialization: 'Orthopaedics',
  status: DoctorStatus.onLeave,
);

Future<FakeDirectoryRepository> openDoctors(
  WidgetTester tester, {
  bool canWrite = true,
  List<DirectoryDoctor> rows = const [rao, iyer],
  Size size = phoneSize,
}) async {
  final repo = FakeDirectoryRepository(rows: rows);
  await pumpApp(
    tester,
    testServices(
      session: staffSession(
        role: canWrite ? 'Hospital Manager' : 'Receptionist',
        permissions: {
          ...allViewPermissions,
          if (canWrite) ...{'Doctors.Add', 'Doctors.Edit', 'Doctors.Delete'},
        },
      ),
      directory: repo,
    ),
    size: size,
    location: '/doctors',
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
  testWidgets('cards show each doctor; search and availability filter', (
    tester,
  ) async {
    await openDoctors(tester);

    expect(find.text('Dr Synthetic Rao'), findsOneWidget);
    expect(find.text('D021'), findsOneWidget);
    expect(find.text('Mon–Sat, 10:00–14:00'), findsOneWidget);
    expect(find.text('Hours not set'), findsOneWidget);

    await tapVisible(tester, find.text('On leave (1)'));
    expect(find.text('Dr Synthetic Rao'), findsNothing);
    expect(find.text('Dr Synthetic Iyer'), findsOneWidget);

    await tapVisible(tester, find.text('All (2)'));
    await typeInto(tester, 'doctors-search', 'cardio');
    expect(find.text('Dr Synthetic Rao'), findsOneWidget);
    expect(find.text('Dr Synthetic Iyer'), findsNothing);
  });

  testWidgets('adding needs the required fields, then saves', (tester) async {
    final repo = await openDoctors(tester);

    await tapVisible(tester, find.byKey(const ValueKey('doctors-add')));
    await tapVisible(tester, find.byKey(const ValueKey('df-save')));
    expect(find.text('Fill in every field marked *.'), findsOneWidget);
    expect(repo.saved, isEmpty);

    await typeInto(tester, 'df-name', 'Dr Synthetic New');
    await typeInto(tester, 'df-specialization', 'Paediatrics');
    await typeInto(tester, 'df-phone', '9000000040');
    await typeInto(tester, 'df-experience', '3 years');
    await typeInto(tester, 'df-availability', 'Mon–Fri, 09:00–13:00');
    await tapVisible(tester, find.byKey(const ValueKey('df-save')));

    final sent = repo.saved.single;
    expect(sent.id, isNull);
    expect(sent.hospital, 7);
    expect(sent.draft.toJson(7), containsPair('specialization', 'Paediatrics'));
    expect(sent.draft.status, DoctorStatus.available);
    expect(find.text('Doctor added.'), findsOneWidget);
    expect(find.text('Dr Synthetic New'), findsOneWidget);
  });

  testWidgets('details lead to edit; a status change is saved', (tester) async {
    final repo = await openDoctors(tester);

    await tapVisible(tester, find.text('Dr Synthetic Rao'));
    expect(find.text('Doctor details'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('doctor-edit')));
    expect(find.text('Edit Dr Synthetic Rao'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('df-status')));
    await tester.tap(find.text('On Leave').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('df-save')));

    expect(repo.saved.single.id, 21);
    expect(repo.saved.single.draft.status, DoctorStatus.onLeave);
    expect(find.text('Doctor updated.'), findsOneWidget);
  });

  testWidgets('deleting warns about appointments and asks first', (
    tester,
  ) async {
    final repo = await openDoctors(tester);

    await tapVisible(tester, find.text('Dr Synthetic Rao'));
    await tapVisible(tester, find.byKey(const ValueKey('doctor-delete')));
    expect(find.text('Delete doctor?'), findsOneWidget);
    expect(find.textContaining('On Leave'), findsWidgets);
    await tapVisible(tester, find.text('Delete doctor'));

    expect(repo.deleted, [21]);
    expect(find.text('Doctor deleted.'), findsOneWidget);
    expect(find.text('Dr Synthetic Rao'), findsNothing);
  });

  testWidgets('without Doctors Add, Edit or Delete the page only reads', (
    tester,
  ) async {
    await openDoctors(tester, canWrite: false);

    expect(find.byKey(const ValueKey('doctors-add')), findsNothing);
    await tapVisible(tester, find.text('Dr Synthetic Rao'));
    expect(find.byKey(const ValueKey('doctor-edit')), findsNothing);
    expect(find.byKey(const ValueKey('doctor-delete')), findsNothing);
  });

  testWidgets('an empty hospital invites adding a doctor', (tester) async {
    await openDoctors(tester, rows: const []);

    expect(find.text('No doctors yet'), findsOneWidget);
  });

  testWidgets('the page, details and form lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openDoctors(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.text('Dr Synthetic Rao'));
      expect(tester.takeException(), isNull, reason: 'details $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('doctor-edit')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
