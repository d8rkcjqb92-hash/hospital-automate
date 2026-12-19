import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/theme/app_colors.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/patient/data/record_models.dart';
import 'package:hms_mobile/features/pharmacy/data/pharmacy_models.dart';

import 'package:hms_mobile/features/doctor/data/doctor_models.dart';

import '../../support/test_app.dart';

// Synthetic data only.
const pharmacyPermissions = {
  'Dashboard.View',
  'Pharmacy.View',
  'Prescriptions.View',
  'Inventory.View',
  'Compounders.View',
};

SessionState pharmacySession({String role = 'Pharmacist'}) => SessionState(
  user: const SessionUser(id: 92, displayName: 'pharm.test', firstName: 'Test'),
  hospitals: [
    HospitalContext(
      id: 1,
      name: 'Test General Hospital',
      role: role,
      permissions: pharmacyPermissions,
    ),
  ],
  activeHospitalId: 1,
);

const rx = Prescription(
  id: 3,
  status: 'Confirmed',
  patientName: 'Test Pharmacy Patient',
  patientUhid: 'UH-0042',
  doctorName: 'Dr Test',
  items: [
    PrescriptionItem(
      id: 7,
      name: 'Paracip 500',
      dosage: '500 mg',
      frequency: 'TID',
      duration: '5 days',
      quantity: 10,
      dispensedQuantity: 0,
    ),
  ],
);

final stock = [
  Medicine(
    id: 1,
    name: 'Paracip 500',
    quantity: 50,
    batch: 'PB1',
    expiryDate: DateTime(2030, 1, 1),
    genericName: 'Paracetamol',
    reorderLevel: 10,
  ),
  const Medicine(
    id: 5,
    name: 'Calpol 500',
    quantity: 30,
    batch: 'CB1',
    genericName: 'Paracetamol',
    reorderLevel: 10,
  ),
];

FakePharmacyRepository pharmacyRepo() => FakePharmacyRepository(
  stock: stock,
  prescriptionRows: const [rx],
  dispenseResult: const DispenseResult(
    prescriptionId: 3,
    status: 'Dispensed',
    remaining: {7: 0},
    sales: [],
    invoiceNumber: 'INV-TEST-1',
    invoiceTotal: 40,
  ),
);

Future<FakePharmacyRepository> pumpPharmacy(
  WidgetTester tester,
  String location, {
  FakePharmacyRepository? repository,
  SessionState? session,
  AppLanguage language = AppLanguage.en,
}) async {
  final repo = repository ?? pharmacyRepo();
  await pumpApp(
    tester,
    testServices(
      session: session ?? pharmacySession(),
      pharmacy: repo,
      language: language,
    ),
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

void main() {
  group('pharmacy home', () {
    testWidgets('shows server stock counts and the pending queue', (
      tester,
    ) async {
      await pumpPharmacy(tester, '/');
      expect(find.text('Medicine batches'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(find.text('38'), findsOneWidget); // in stock = 40 − 2
      expect(find.text('Prescriptions to dispense'), findsOneWidget);
      expect(find.textContaining('expires within 30 days'), findsOneWidget);
    });

    testWidgets('a failing part shows "not available", the rest still shows', (
      tester,
    ) async {
      final repo = pharmacyRepo()
        ..readError = const ApiException(kind: ApiErrorKind.server);
      await pumpPharmacy(tester, '/', repository: repo);
      expect(find.text('Medicine batches'), findsOneWidget);
      expect(find.text('Not available right now'), findsWidgets);
    });

    testWidgets('is shown in Hindi', (tester) async {
      await pumpPharmacy(tester, '/', language: AppLanguage.hi);
      expect(find.text('दवा बैच'), findsOneWidget);
    });
  });

  group('pharmacy page', () {
    testWidgets('queue lists prescriptions to dispense and opens one', (
      tester,
    ) async {
      final repo = await pumpPharmacy(tester, '/pharmacy');
      expect(find.textContaining('RX-3'), findsOneWidget);
      expect(repo.queueRequests.first, [
        'Confirmed',
        'Pending',
        'Partially Dispensed',
      ]);
      await tapVisible(tester, find.textContaining('RX-3'));
      expect(find.text('Paracip 500'), findsWidgets);
      expect(find.text('Prescribed 10 · Issued 0 · Left 10'), findsOneWidget);
    });

    testWidgets('medicines view filters by stock level and is read-only', (
      tester,
    ) async {
      final repo = pharmacyRepo()
        ..stock = [
          ...stock,
          const Medicine(
            id: 9,
            name: 'Empty Syrup',
            quantity: 0,
            reorderLevel: 5,
          ),
        ];
      await pumpPharmacy(tester, '/pharmacy', repository: repo);
      await tapVisible(tester, find.text('Medicines'));
      expect(find.text('Empty Syrup'), findsOneWidget);
      expect(find.textContaining('Stock is read-only here'), findsOneWidget);
      await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Out of stock'));
      expect(find.text('Paracip 500'), findsNothing);
      expect(find.text('Empty Syrup'), findsOneWidget);
    });

    testWidgets('a nurse keeps the placeholder at /pharmacy', (tester) async {
      await pumpPharmacy(
        tester,
        '/pharmacy',
        session: pharmacySession(role: 'Nurse'),
      );
      expect(find.textContaining('not in the mobile app yet'), findsOneWidget);
    });
  });

  group('dispensing', () {
    testWidgets(
      'pre-selects a batch, confirms, sends once and shows the result',
      (tester) async {
        final repo = pharmacyRepo()..gate = Completer<void>();
        await pumpPharmacy(
          tester,
          '/pharmacy/prescriptions/3',
          repository: repo,
        );
        expect(find.textContaining('UH-0042'), findsWidgets);
        expect(find.text('In stock'), findsWidgets);

        await tapVisible(tester, find.byKey(const Key('dispense')));
        expect(find.text('Dispense these medicines?'), findsOneWidget);
        expect(
          find.textContaining('Paracip 500 × 10 (Batch PB1)'),
          findsOneWidget,
        );
        await tester.tap(find.text('Dispense').last); // the dialog's confirm
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(
          find.byKey(const Key('dispense')),
          warnIfMissed: false,
        ); // again while sending
        await tester.pump();
        expect(repo.dispensed, hasLength(1));
        expect(repo.dispensed.single, {
          'prescription': 3,
          'partial': false,
          'lines': [
            {'item': 7, 'medicine': 1, 'quantity': 10},
          ],
        });
        repo.gate!.complete();
        await tester.pumpAndSettle();
        expect(find.textContaining('Dispensed in full'), findsOneWidget);
        expect(find.textContaining('INV-TEST-1'), findsOneWidget);
      },
    );

    testWidgets('the "At most" hint is readable on the card (finding 2)', (
      tester,
    ) async {
      await pumpPharmacy(tester, '/pharmacy/prescriptions/3');
      final field = tester.widget<TextField>(find.byKey(const Key('qty-7')));
      expect(field.decoration!.helperText, startsWith('At most'));
      expect(field.decoration!.helperStyle!.color, AppColors.onCard);
    });

    testWidgets('more than prescribed is stopped before sending', (
      tester,
    ) async {
      final repo = await pumpPharmacy(tester, '/pharmacy/prescriptions/3');
      await tester.ensureVisible(find.byKey(const Key('qty-7')));
      await tester.enterText(find.byKey(const Key('qty-7')), '11');
      await tester.pump();
      await tapVisible(tester, find.byKey(const Key('dispense')));
      expect(
        find.textContaining('at most 10 can still be issued'),
        findsOneWidget,
      );
      expect(repo.dispensed, isEmpty);
    });

    testWidgets('a server refusal is explained and nothing shows as issued', (
      tester,
    ) async {
      final repo = pharmacyRepo()
        ..writeError = const ApiException(
          kind: ApiErrorKind.conflict,
          statusCode: 409,
        );
      await pumpPharmacy(tester, '/pharmacy/prescriptions/3', repository: repo);
      await tapVisible(tester, find.byKey(const Key('dispense')));
      await tapVisible(tester, find.text('Dispense').last);
      expect(
        find.text('This prescription has already been dispensed.'),
        findsOneWidget,
      );
      expect(find.textContaining('Dispensed in full'), findsNothing);
    });

    testWidgets(
      'a paper prescription awaiting verification cannot be dispensed',
      (tester) async {
        final repo = pharmacyRepo()
          ..prescriptionRows = const [
            Prescription(
              id: 3,
              status: 'Pending Verification',
              items: [
                PrescriptionItem(id: 7, name: 'Paracip 500', quantity: 10),
              ],
            ),
          ];
        await pumpPharmacy(
          tester,
          '/pharmacy/prescriptions/3',
          repository: repo,
        );
        expect(
          find.textContaining('must be verified by a second pharmacist'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('dispense')), findsNothing);
      },
    );

    testWidgets('only a pharmacist is offered a same-salt substitute', (
      tester,
    ) async {
      await pumpPharmacy(tester, '/pharmacy/prescriptions/3');
      await tapVisible(tester, find.byKey(const Key('batch-7')));
      expect(find.textContaining('Substitute: Calpol 500'), findsWidgets);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await pumpPharmacy(
        tester,
        '/pharmacy/prescriptions/3',
        session: pharmacySession(role: 'Compounder'),
      );
      await tapVisible(tester, find.byKey(const Key('batch-7')));
      expect(find.textContaining('Substitute: Calpol 500'), findsNothing);
    });

    testWidgets('fits a small phone without overflow', (tester) async {
      await pumpApp(
        tester,
        testServices(session: pharmacySession(), pharmacy: pharmacyRepo()),
        size: smallPhoneSize,
        location: '/pharmacy/prescriptions/3',
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('F5 returns and the P1-10 H1 register (web parity)', () {
    FakePharmacyRepository withSales() => pharmacyRepo()
      ..saleRows = const [
        PharmacySale(
          id: 31,
          quantity: 10,
          returnedQuantity: 2,
          medicineName: 'Synthetic Amoxicillin',
          patientName: 'Synthetic Patient',
        ),
        PharmacySale(
          id: 32,
          quantity: 5,
          returnedQuantity: 5,
          medicineName: 'Synthetic Cetirizine',
          patientName: 'Synthetic Patient',
        ),
      ]
      ..h1Rows = const [
        H1RegisterRow(
          sale: 'SALE-40',
          date: '2026-11-28',
          patient: 'Synthetic H1 Patient',
          prescriber: 'Dr Synthetic',
          prescriberRegistration: 'REG-SYN-1',
          medicine: 'Synthetic Tramadol',
          schedule: 'H1',
          batch: 'B-SYN',
          quantity: 10,
        ),
      ];

    Future<FakePharmacyRepository> openRecords(
      WidgetTester tester, {
      String role = 'Pharmacist',
    }) async {
      final repo = await pumpPharmacy(
        tester,
        '/pharmacy',
        repository: withSales(),
        session: pharmacySession(role: role),
      );
      await tapVisible(tester, find.text('Returns & register'));
      return repo;
    }

    Finder field(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(EditableText),
    );

    testWidgets('a sold medicine is returned within what is left', (
      tester,
    ) async {
      final repo = await openRecords(tester);

      expect(find.text('SALE-31 · Synthetic Amoxicillin'), findsOneWidget);
      expect(find.byKey(const ValueKey('sale-return-32')), findsNothing);
      await tapVisible(tester, find.byKey(const ValueKey('sale-return-31')));
      await tester.enterText(field('return-qty'), '9');
      await tester.enterText(field('return-reason'), 'Course stopped');
      await tester.pump();
      await tapVisible(tester, find.byKey(const ValueKey('return-save')));
      expect(find.text('Enter a quantity from 1 to 8.'), findsOneWidget);
      expect(repo.returns, isEmpty);

      await tester.enterText(field('return-qty'), '3');
      await tapVisible(tester, find.byKey(const ValueKey('return-restock')));
      await tapVisible(tester, find.byKey(const ValueKey('return-save')));

      expect(repo.returns.single, (
        sale: 31,
        quantity: 3,
        reason: 'Course stopped',
        restock: true,
      ));
      expect(find.textContaining('Return recorded. Refund'), findsOneWidget);
    });

    testWidgets('the H1 register lists scheduled sales', (tester) async {
      await openRecords(tester);

      expect(find.text('Schedule H1 register'), findsOneWidget);
      expect(find.text('Synthetic Tramadol (H1)'), findsOneWidget);
      expect(find.textContaining('REG-SYN-1'), findsOneWidget);
    });

    testWidgets('the four views and the records lay out at the standards', (
      tester,
    ) async {
      for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await pumpApp(
          tester,
          testServices(session: pharmacySession(), pharmacy: withSales()),
          size: size,
          location: '/pharmacy',
        );
        expect(tester.takeException(), isNull, reason: 'tabs $size ×$scale');
        await tapVisible(tester, find.text('Returns & register'));
        expect(tester.takeException(), isNull, reason: 'records $size ×$scale');
        await tapVisible(tester, find.byKey(const ValueKey('sale-return-31')));
        expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      }
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    testWidgets('a compounder sees sales but neither returns nor H1', (
      tester,
    ) async {
      await openRecords(tester, role: 'Compounder');

      expect(find.text('SALE-31 · Synthetic Amoxicillin'), findsOneWidget);
      expect(find.byKey(const ValueKey('sale-return-31')), findsNothing);
      expect(find.text('Schedule H1 register'), findsNothing);
    });
  });

  group('F13: paper prescriptions (web parity)', () {
    Prescription paper({int transcribedBy = 50}) => Prescription(
      id: 9,
      status: Prescription.pendingVerification,
      patientName: 'Synthetic Paper Patient',
      source: Prescription.paperSource,
      originalPrescriberName: 'Dr Outside',
      originalPrescriberRegistration: 'REG-9',
      originalPrescriptionDate: DateTime(2026, 11, 29),
      transcribedBy: transcribedBy,
      transcribedByName: 'Synthetic Transcriber',
      items: rx.items,
    );

    Finder field(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(EditableText),
    );

    testWidgets('another pharmacist verifies it against the paper', (
      tester,
    ) async {
      final repo = pharmacyRepo()..prescriptionRows = [paper()];
      await pumpPharmacy(tester, '/pharmacy/prescriptions/9', repository: repo);

      expect(
        find.textContaining('Paper prescription signed by Dr Outside (REG-9)'),
        findsOneWidget,
      );
      expect(find.textContaining('Not verified yet'), findsOneWidget);
      await tapVisible(tester, find.byKey(const ValueKey('rx-verify')));

      expect(repo.verified, [9]);
      expect(
        find.text('RX-9 verified; it can now be dispensed.'),
        findsOneWidget,
      );
    });

    testWidgets('the transcriber cannot verify their own copy', (tester) async {
      final repo = pharmacyRepo()
        ..prescriptionRows = [paper(transcribedBy: 92)];
      await pumpPharmacy(tester, '/pharmacy/prescriptions/9', repository: repo);

      expect(
        find.text(
          'Someone other than the person who transcribed it must verify it.',
        ),
        findsOneWidget,
      );
      await tapVisible(tester, find.byKey(const ValueKey('rx-verify')));
      expect(repo.verified, isEmpty);
    });

    testWidgets('a paper prescription is transcribed for verification', (
      tester,
    ) async {
      final repo = pharmacyRepo()
        ..lookupRows = const [
          PatientSummary(id: 4, name: 'Synthetic Paper Patient'),
        ];
      await pumpPharmacy(tester, '/pharmacy', repository: repo);

      await tapVisible(tester, find.byKey(const ValueKey('rx-transcribe')));
      await tapVisible(tester, find.byKey(const ValueKey('tp-save')));
      expect(
        find.text('Choose the patient named on the paper prescription.'),
        findsOneWidget,
      );

      await tester.enterText(field('tp-patient-search'), 'paper');
      await tapVisible(tester, find.byKey(const ValueKey('tp-find')));
      await tapVisible(tester, find.text('Synthetic Paper Patient'));
      await tester.enterText(field('tp-prescriber'), 'Dr Outside');
      await tester.enterText(field('tp-registration'), 'REG-1');
      await tester.enterText(field('tp-line-0-name'), 'Synthetic Para 500');
      await tester.pump();
      await tapVisible(tester, find.byKey(const ValueKey('tp-save')));

      final sent = repo.transcribed.single;
      expect(sent.patientId, 4);
      expect(sent.toJson(1)['original_prescriber_name'], 'Dr Outside');
      expect(sent.lines.single.name, 'Synthetic Para 500');
      expect(find.textContaining('Not verified yet'), findsOneWidget);
    });

    testWidgets('a compounder cannot transcribe', (tester) async {
      await pumpPharmacy(
        tester,
        '/pharmacy',
        session: pharmacySession(role: 'Compounder'),
      );

      expect(find.byKey(const ValueKey('rx-transcribe')), findsNothing);
    });
  });
}
