import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/features/reception/data/patient_record.dart';

import '../../support/fake_reception_repository.dart';
import '../../support/role_permissions.dart';
import '../../support/test_app.dart';

// The front desk's /patients, web parity (src/pages/Patients.jsx).
// Synthetic data only.

const asha = PatientSummary(
  id: 1,
  name: 'Synthetic Asha',
  uhid: 'TGH-2026-000001',
  age: 34,
  gender: 'Female',
  phone: '9876500001',
);
const bina = PatientSummary(id: 2, name: 'Synthetic Bina', age: 50);
const chetan = PatientSummary(id: 3, name: 'Synthetic Chetan', age: 7);

final ashaRecord = PatientRecord(
  id: 1,
  uhid: 'TGH-2026-000001',
  values: {
    PatientField.name: 'Synthetic Asha',
    PatientField.age: '34',
    PatientField.gender: 'Female',
    PatientField.phone: '9876500001',
    PatientField.condition: 'Synthetic fever',
    PatientField.addressLine: '1 Test Lane',
    PatientField.city: 'Testpur',
    PatientField.idType: 'Aadhaar',
    PatientField.idLast4: '1234',
  },
);

FakeReceptionRepository desk() => FakeReceptionRepository()
  ..pages = const {
    1: PatientListPage(rows: [asha, bina], count: 3, hasNext: true),
    2: PatientListPage(rows: [chetan], count: 3, hasNext: false),
  }
  ..records = {1: ashaRecord};

SessionState deskSession({bool canEdit = true}) => staffSession(
  role: 'Receptionist',
  permissions: canEdit
      ? receptionistPermissions
      : receptionistPermissions.difference({'Patients.Edit'}),
);

Future<FakeReceptionRepository> openPatients(
  WidgetTester tester, {
  FakeReceptionRepository? reception,
  FakeDoctorRepository? doctor,
  bool canEdit = true,
  Size size = phoneSize,
}) async {
  final repo = reception ?? desk();
  await pumpApp(
    tester,
    testServices(
      session: deskSession(canEdit: canEdit),
      doctor: doctor ?? FakeDoctorRepository(),
      reception: repo,
    ),
    size: size,
    location: '/patients',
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
  testWidgets('the hospital\'s patients are listed page by page', (
    tester,
  ) async {
    final repo = await openPatients(tester);

    expect(find.text('Synthetic Asha'), findsOneWidget);
    expect(find.text('Page 1 of 2 · 3 patients'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('patients-next')));

    expect(repo.pagesAsked, [1, 2]);
    expect(find.text('Synthetic Chetan'), findsOneWidget);
    expect(find.text('Synthetic Asha'), findsNothing);
  });

  testWidgets('a search replaces the list until it is cleared', (tester) async {
    final doctor = FakeDoctorRepository(patients: const [chetan]);
    await openPatients(tester, doctor: doctor);

    await typeInto(tester, 'reception-search', 'chetan');
    await tapVisible(tester, find.byKey(const Key('reception-search-submit')));
    expect(find.text('Synthetic Asha'), findsNothing);
    expect(find.text('Synthetic Chetan'), findsOneWidget);

    await tapVisible(tester, find.text('Clear search'));
    expect(find.text('Synthetic Asha'), findsOneWidget);
  });

  testWidgets('details show the full record', (tester) async {
    await openPatients(tester);

    await tapVisible(tester, find.text('Synthetic Asha'));

    expect(find.text('Patient details'), findsOneWidget);
    expect(find.text('TGH-2026-000001'), findsWidgets);
    expect(find.text('Aadhaar ending 1234'), findsOneWidget);
    expect(find.text('1 Test Lane, Testpur'), findsOneWidget);
  });

  testWidgets('edit checks like the web, then saves every field', (
    tester,
  ) async {
    final repo = await openPatients(tester);

    await tapVisible(tester, find.text('Synthetic Asha'));
    await tapVisible(tester, find.byKey(const ValueKey('patient-edit')));
    expect(find.text('Edit patient'), findsOneWidget);
    await tapVisible(tester, find.text('More details (optional)'));
    await typeInto(tester, 'pf-${PatientField.pincode}', '12');
    await tapVisible(tester, find.byKey(const ValueKey('pf-save')));
    expect(find.text('A PIN code has 6 digits.'), findsOneWidget);
    expect(repo.updated, isEmpty);

    await typeInto(tester, 'pf-${PatientField.pincode}', '800001');
    await typeInto(tester, 'pf-${PatientField.city}', 'Newtown');
    await tapVisible(tester, find.byKey(const ValueKey('pf-save')));

    final saved = repo.updated.single;
    expect(saved[PatientField.city], 'Newtown');
    expect(saved[PatientField.pincode], '800001');
    expect(saved.toJson(7)['age'], 34);
    expect(find.text('Patient updated successfully.'), findsOneWidget);
  });

  testWidgets('without Patients.Edit there is no Edit or Remove', (
    tester,
  ) async {
    await openPatients(tester, canEdit: false);

    await tapVisible(tester, find.text('Synthetic Asha'));

    expect(find.byKey(const ValueKey('patient-edit')), findsNothing);
    expect(find.byKey(const ValueKey('patient-remove')), findsNothing);
    expect(find.byKey(const ValueKey('patient-close')), findsOneWidget);
  });

  testWidgets('removing needs a reason and the patient\'s name', (
    tester,
  ) async {
    final repo = await openPatients(tester);

    await tapVisible(tester, find.text('Synthetic Asha'));
    await tapVisible(tester, find.byKey(const ValueKey('patient-remove')));
    expect(find.text('Remove patient?'), findsOneWidget);

    await typeInto(tester, 'remove-reason', 'Registered twice');
    await tapVisible(tester, find.byKey(const ValueKey('remove-confirm')));
    expect(repo.removed, isEmpty);

    await typeInto(tester, 'remove-name', 'synthetic asha');
    await tapVisible(tester, find.byKey(const ValueKey('remove-confirm')));

    expect(repo.removed.single, (1, 'Registered twice'));
    expect(
      find.text(
        'Patient removed. The record is kept with your name and the reason.',
      ),
      findsOneWidget,
    );
  });

  test('the edit checks follow the web form', () {
    final bad = ashaRecord.copyWith({
      PatientField.age: '131',
      PatientField.emergencyName: 'Synthetic Kin',
      PatientField.idType: '',
      PatientField.payerType: 'Insurance',
    });

    expect(checkPatient(ashaRecord), isEmpty);
    expect(checkPatient(bad), {
      PatientField.age: PatientProblem.ageRange,
      PatientField.emergencyPhone: PatientProblem.emergencyPhoneMissing,
      PatientField.idType: PatientProblem.idTypeMissing,
      PatientField.payerName: PatientProblem.payerNameMissing,
    });
    expect(ashaRecord.toJson(7)[PatientField.dateOfBirth], isNull);
  });

  testWidgets('the list, details and form lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openPatients(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.text('Synthetic Asha'));
      expect(tester.takeException(), isNull, reason: 'details $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('patient-edit')));
      await tapVisible(tester, find.text('More details (optional)'));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
