import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/features/doctor/data/document_pdf.dart';
import 'package:hms_mobile/features/doctor/data/visit_documents.dart';
import 'package:hms_mobile/features/doctors/data/directory_repository.dart';

import 'package:hms_mobile/features/doctor/ui/immunizations_section.dart';

import '../../support/test_app.dart';

// Consultation "Certificates & referrals" (web VisitDocuments.jsx).
// Synthetic data only.

SessionState doctorSession() => SessionState(
  user: const SessionUser(id: 90, displayName: 'dr.test', firstName: 'Test'),
  hospitals: [
    HospitalContext(
      id: 1,
      name: 'Test General Hospital',
      role: 'Doctor',
      permissions: const {
        'Dashboard.View',
        'Patients.View',
        'Appointments.View',
        'Queue.View',
        'Doctors.View',
        'Laboratory.View',
        'Prescriptions.View',
      },
    ),
  ],
  activeHospitalId: 1,
);

const openVisit = Visit(
  id: 5,
  status: Visit.inConsultation,
  patientId: 2,
  patientName: 'Test Patient Two',
  doctorId: 3,
  hospitalId: 1,
  visitType: 'OPD',
);

Future<FakeVisitDocumentsRepository> openConsultation(
  WidgetTester tester, {
  FakeVisitDocumentsRepository? documents,
  Size size = phoneSize,
  FakeDeviceFiles? files,
}) async {
  final repo = documents ?? FakeVisitDocumentsRepository();
  await pumpApp(
    tester,
    testServices(
      session: doctorSession(),
      doctor: FakeDoctorRepository(visitRows: const [openVisit]),
      directory: FakeDirectoryRepository(
        rows: const [
          DirectoryDoctor(id: 3, name: 'Dr Test Doctor'),
          DirectoryDoctor(
            id: 21,
            name: 'Dr Synthetic Rao',
            specialization: 'Cardiology',
          ),
        ],
      ),
      visitDocuments: repo,
      deviceFiles: files,
    ),
    size: size,
    location: '/consultation/5',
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

Future<void> choose(WidgetTester tester, String key, String option) async {
  await tapVisible(tester, find.byKey(ValueKey(key)));
  await tester.tap(find.text(option).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a sick-leave certificate needs an end date; fitness does not', (
    tester,
  ) async {
    final repo = await openConsultation(tester);

    await tapVisible(tester, find.byKey(const ValueKey('doc-issue')));
    await tapVisible(tester, find.byKey(const ValueKey('cert-save')));
    expect(find.text('A sick-leave certificate needs an end date.'), findsOne);
    expect(repo.issued, isEmpty);

    await choose(tester, 'cert-kind', 'Fitness');
    await typeInto(tester, 'cert-diagnosis', 'Synthetic recovery');
    await tapVisible(tester, find.byKey(const ValueKey('cert-save')));

    final sent = repo.issued.single;
    expect(sent.kind, 'Fitness');
    expect(sent.patientId, 2);
    expect(sent.toJson()['end_date'], isNull);
    expect(find.text('Certificate issued.'), findsOneWidget);
    expect(find.text('Certificate: Fitness'), findsOneWidget);
  });

  testWidgets('a referral outside the hospital names the facility', (
    tester,
  ) async {
    final repo = await openConsultation(tester);

    await tapVisible(tester, find.byKey(const ValueKey('doc-refer')));
    await choose(tester, 'ref-target', 'Outside doctor or facility');
    await tapVisible(tester, find.byKey(const ValueKey('ref-save')));
    expect(find.text('Fill in every field marked *.'), findsOneWidget);

    await typeInto(tester, 'ref-external', 'Synthetic Heart Clinic');
    await typeInto(tester, 'ref-reason', 'Synthetic echo needed');
    await tapVisible(tester, find.byKey(const ValueKey('ref-save')));

    final sent = repo.referred.single;
    expect(sent.toDoctorId, isNull);
    expect(sent.toJson()['referred_to_external'], 'Synthetic Heart Clinic');
    expect(sent.visitId, 5);
    expect(find.text('Referral sent.'), findsOneWidget);
    expect(find.text('Referral to Synthetic Heart Clinic'), findsOneWidget);
  });

  testWidgets('an internal referral offers the other doctors only', (
    tester,
  ) async {
    final repo = await openConsultation(tester);

    await tapVisible(tester, find.byKey(const ValueKey('doc-refer')));
    await tapVisible(tester, find.byKey(const ValueKey('ref-doctor')));
    expect(find.text('Dr Synthetic Rao (Cardiology)'), findsWidgets);
    expect(find.textContaining('Dr Test Doctor'), findsNothing);
    await tester.tap(find.text('Dr Synthetic Rao (Cardiology)').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'ref-reason', 'Synthetic second opinion');
    await tapVisible(tester, find.byKey(const ValueKey('ref-save')));

    expect(repo.referred.single.toDoctorId, 21);
  });

  testWidgets('a referral\'s status is changed from the list', (tester) async {
    final repo = await openConsultation(
      tester,
      documents: FakeVisitDocumentsRepository(
        referralRows: const [
          Referral(id: 5, status: 'Pending', toExternal: 'Synthetic Clinic'),
        ],
      ),
    );

    await choose(tester, 'ref-status-5', 'Accepted');

    expect(repo.statusChanges.single, (5, 'Accepted'));
    expect(find.text('Referral marked accepted.'), findsOneWidget);
  });

  group('printing (web PrintSheet / ClinicalDocuments)', () {
    final certificate = MedicalCertificate(
      id: 4,
      kind: 'Sick leave',
      diagnosis: 'Synthetic viral fever',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 3),
      issuedAt: DateTime(2026, 12, 1, 10),
      doctorName: 'Dr Test Doctor',
      party: const PrintedParty(
        hospitalName: 'Test General Hospital',
        patientName: 'Test Patient Two',
        patientAge: 30,
        patientGender: 'Female',
      ),
    );

    test('the certificate says what the web prints', () async {
      expect(
        certificateStatement(certificate),
        'This is to certify that the patient was under my treatment and is '
        'advised rest 01 Dec 2026 to 03 Dec 2026.',
      );
      expect(certificate.party.patientLine, 'Test Patient Two, 30 y, Female');
      final bytes = await certificatePdf(certificate);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    testWidgets('a certificate and a referral open in the print dialog', (
      tester,
    ) async {
      final files = FakeDeviceFiles();
      await openConsultation(
        tester,
        files: files,
        documents: FakeVisitDocumentsRepository(
          certificateRows: [certificate],
          referralRows: const [
            Referral(
              id: 5,
              status: 'Pending',
              toExternal: 'Synthetic Clinic',
              reason: 'Synthetic second opinion',
            ),
          ],
        ),
      );

      await tapVisible(tester, find.byKey(const ValueKey('cert-print-4')));
      await tapVisible(tester, find.byKey(const ValueKey('ref-print-5')));

      expect(files.pdfs.map((p) => p.$1), ['CERT-4', 'REF-5']);
      for (final (_, bytes) in files.pdfs) {
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      }
    });

    testWidgets('a print that fails says so', (tester) async {
      final files = FakeDeviceFiles()..printError = StateError('no printer');
      await openConsultation(
        tester,
        files: files,
        documents: FakeVisitDocumentsRepository(certificateRows: [certificate]),
      );

      await tapVisible(tester, find.byKey(const ValueKey('cert-print-4')));

      expect(
        find.text(
          'The document could not be prepared for printing. Try again.',
        ),
        findsOneWidget,
      );
    });
  });

  group('vaccinations (web VisitImmunizations)', () {
    final day = DateUtils.dateOnly(DateTime.now());

    testWidgets('recording a dose needs the vaccine, then saves it', (
      tester,
    ) async {
      final repo = await openConsultation(tester);

      await tapVisible(tester, find.byKey(const ValueKey('vac-record')));
      await tapVisible(tester, find.byKey(const ValueKey('vac-save')));
      expect(find.text('Name the vaccine.'), findsOneWidget);
      expect(repo.recorded, isEmpty);

      await typeInto(tester, 'vac-vaccine', 'Synthetic Hepatitis B');
      await choose(tester, 'vac-route', 'Intramuscular');
      await typeInto(tester, 'vac-site', 'Left deltoid');
      await tapVisible(tester, find.byKey(const ValueKey('vac-save')));

      final sent = repo.recorded.single;
      expect(sent.vaccine, 'Synthetic Hepatitis B');
      expect(sent.doseNumber, 1);
      expect(sent.administeredOn, day);
      expect(sent.toJson(patientId: 2)['route'], 'IM');
      expect(find.text('Dose recorded.'), findsOneWidget);
      expect(find.text('Synthetic Hepatitis B'), findsOneWidget);
    });

    testWidgets('doses show due or overdue; a dose is corrected', (
      tester,
    ) async {
      final documents = FakeVisitDocumentsRepository()
        ..doseRows = [
          ImmunizationDose(
            id: 7,
            vaccine: 'Synthetic BCG',
            administeredOn: day.subtract(const Duration(days: 60)),
            nextDueOn: day.subtract(const Duration(days: 1)),
          ),
          ImmunizationDose(
            id: 8,
            vaccine: 'Synthetic Polio',
            administeredOn: day,
            nextDueOn: day.add(const Duration(days: 30)),
          ),
        ];
      final repo = await openConsultation(tester, documents: documents);

      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Due'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('dose-edit-7')));
      expect(find.text('Correct dose'), findsOneWidget);
      await typeInto(tester, 'vac-batch', 'SYN-42');
      await tapVisible(tester, find.byKey(const ValueKey('vac-save')));

      expect(repo.corrected.single.$1, 7);
      expect(repo.corrected.single.$2.batchNumber, 'SYN-42');
      expect(repo.corrected.single.$2.toJson().containsKey('patient'), isFalse);
      expect(find.text('Dose corrected.'), findsOneWidget);
    });

    test('dose checks follow the web form', () {
      DoseDraft dose({int number = 1, DateTime? next, String vaccine = 'X'}) =>
          DoseDraft(
            vaccine: vaccine,
            doseNumber: number,
            administeredOn: DateTime(2026, 11, 30),
            nextDueOn: next,
          );

      expect(doseProblem(dose()), isNull);
      expect(doseProblem(dose(vaccine: ' ')), DoseProblem.vaccineMissing);
      expect(doseProblem(dose(number: 0)), DoseProblem.doseNumber);
      expect(
        doseProblem(dose(next: DateTime(2026, 11, 30))),
        DoseProblem.nextNotAfter,
      );
    });
  });

  group('service orders (web Consultation "Service orders")', () {
    testWidgets('an order needs a service and a quantity of at least 1', (
      tester,
    ) async {
      final repo = await openConsultation(tester);

      await tapVisible(tester, find.byKey(const ValueKey('so-new')));
      await tapVisible(tester, find.byKey(const ValueKey('so-save')));
      expect(find.text('Service name is required.'), findsOneWidget);

      await typeInto(tester, 'so-service', 'Synthetic dressing');
      await typeInto(tester, 'so-quantity', '0');
      await tapVisible(tester, find.byKey(const ValueKey('so-save')));
      expect(find.text('Quantity must be at least 1.'), findsOneWidget);
      expect(repo.savedOrders, isEmpty);

      await typeInto(tester, 'so-quantity', '2');
      await tapVisible(tester, find.byKey(const ValueKey('so-save')));

      final sent = repo.savedOrders.single;
      expect(sent.id, isNull);
      expect(sent.draft.toJson(), {
        'visit': 5,
        'service_name': 'Synthetic dressing',
        'quantity': 2,
        'status': 'Pending',
        'remarks': '',
      });
      expect(find.text('Service order added.'), findsOneWidget);
      expect(find.text('Synthetic dressing'), findsOneWidget);
    });

    testWidgets('the price list suggests services while typing', (
      tester,
    ) async {
      final documents = FakeVisitDocumentsRepository()
        ..catalogue = const [
          (name: 'Synthetic X-ray chest', category: 'Radiology'),
          (name: 'Synthetic ECG', category: 'Cardiology'),
        ];
      final repo = await openConsultation(tester, documents: documents);

      await tapVisible(tester, find.byKey(const ValueKey('so-new')));
      await typeInto(tester, 'so-service', 'x-ray');
      expect(find.text('Synthetic ECG'), findsNothing);
      await tapVisible(tester, find.text('Synthetic X-ray chest'));
      await tapVisible(tester, find.byKey(const ValueKey('so-save')));

      expect(
        repo.savedOrders.single.draft.serviceName,
        'Synthetic X-ray chest',
      );
    });

    testWidgets('an order is edited, or removed with a reason', (tester) async {
      final documents = FakeVisitDocumentsRepository()
        ..orderRows = const [
          ServiceOrder(id: 11, serviceName: 'Synthetic ECG'),
        ];
      final repo = await openConsultation(tester, documents: documents);

      await tapVisible(tester, find.byKey(const ValueKey('so-edit-11')));
      expect(find.text('Edit service order'), findsOneWidget);
      await choose(tester, 'so-status', 'Completed');
      await tapVisible(tester, find.byKey(const ValueKey('so-save')));
      expect(repo.savedOrders.single.id, 11);
      expect(repo.savedOrders.single.draft.status, 'Completed');
      expect(find.text('Service order updated.'), findsOneWidget);

      await tapVisible(tester, find.byKey(const ValueKey('so-remove-11')));
      expect(find.text('Remove this service order?'), findsOneWidget);
      await typeInto(tester, 'so-reason', 'Typo');
      await tapVisible(tester, find.byKey(const ValueKey('so-remove-confirm')));
      expect(repo.removedOrders, isEmpty);
      await typeInto(tester, 'so-reason', 'Ordered for the wrong visit');
      await tapVisible(tester, find.byKey(const ValueKey('so-remove-confirm')));

      expect(repo.removedOrders.single, (11, 'Ordered for the wrong visit'));
      expect(find.text('Service order deleted.'), findsOneWidget);
    });
  });

  testWidgets('the section and its sheets lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openConsultation(
        tester,
        size: size,
        documents: FakeVisitDocumentsRepository(
          referralRows: const [
            Referral(id: 5, status: 'Pending', toExternal: 'Synthetic Clinic'),
          ],
        ),
      );
      expect(tester.takeException(), isNull, reason: 'section $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('doc-refer')));
      expect(tester.takeException(), isNull, reason: 'refer $size ×$scale');
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });

  testWidgets('stocked medicines are suggested while writing a prescription', (
    tester,
  ) async {
    final documents = FakeVisitDocumentsRepository()
      ..formularyRows = const [
        (
          name: 'Synthetic Paracetamol 500',
          genericName: 'paracetamol',
          inStock: true,
        ),
        (
          name: 'Synthetic Ibuprofen 400',
          genericName: 'ibuprofen',
          inStock: false,
        ),
      ];
    await openConsultation(tester, documents: documents);

    await typeInto(tester, 'medicine-name-0', 'i');
    expect(find.text('Synthetic Ibuprofen 400'), findsNothing, reason: '<2');

    await typeInto(tester, 'medicine-name-0', 'ibup');
    expect(find.text('ibuprofen · Out of Stock'), findsOneWidget);
    expect(find.text('Synthetic Paracetamol 500'), findsNothing);

    await typeInto(tester, 'medicine-name-0', 'paracet');
    expect(find.text('paracetamol · In Stock'), findsOneWidget);
    await tapVisible(tester, find.text('Synthetic Paracetamol 500'));

    final field = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const ValueKey('medicine-name-0')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, 'Synthetic Paracetamol 500');
    expect(find.text('paracetamol · In Stock'), findsNothing, reason: 'picked');
  });
}
