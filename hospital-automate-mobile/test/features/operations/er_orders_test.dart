import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/emergency/data/emergency_models.dart';
import 'package:hms_mobile/features/ipd/data/ipd_models.dart';

import '../../support/test_app.dart';
import 'ops_screens_test.dart'
    show erVisit, nursePermissions, session, tapVisible;

// ER orders, medicines, charge slip (web Emergency.jsx, ErActions.jsx) and
// IPD "Release bed" (web IPD.jsx). Synthetic data only.

EmergencyVisit inCare() => const EmergencyVisit(
  id: 6,
  status: ErStatus.underConsultation,
  triageLevel: 'Urgent',
  patientName: 'Test Patient Er',
  visitNumber: 'ER-6',
  medications: [
    ErMedication(
      id: 7,
      name: 'Synthetic Ondansetron',
      dose: '4 mg',
      route: 'IV',
      frequency: 'Stat',
    ),
  ],
);

Future<FakeErCareRepository> openVisit(
  WidgetTester tester, {
  EmergencyVisit? visit,
  Size size = phoneSize,
}) async {
  final care = FakeErCareRepository(
    slip: [
      (
        kind: 'Order',
        description: 'Synthetic CBC',
        status: 'Pending',
        date: DateTime.utc(2026, 11, 30, 9),
      ),
    ],
  );
  await pumpApp(
    tester,
    testServices(
      session: session('Doctor', nursePermissions),
      emergency: FakeEmergencyRepository(visitList: [visit ?? inCare()]),
      erCare: care,
    ),
    size: size,
    location: '/emergency/6',
  );
  return care;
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
  testWidgets('orders and medicines only while the patient is in care', (
    tester,
  ) async {
    await openVisit(tester, visit: erVisit(6, 'Waiting Patient'));
    expect(find.byKey(const Key('er-add-order')), findsNothing);
    expect(find.byKey(const Key('er-add-medicine')), findsNothing);
    expect(find.byKey(const Key('er-charge-slip')), findsOneWidget);
  });

  testWidgets('an order needs a description, then goes out', (tester) async {
    final care = await openVisit(tester);

    await tapVisible(tester, find.byKey(const Key('er-add-order')));
    await tapVisible(tester, find.byKey(const ValueKey('erc-save')));
    expect(find.text('Enter the order description.'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('erc-order-type')));
    await tester.tap(find.text('Imaging').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'erc-order-description', 'Synthetic chest X-ray');
    await tapVisible(tester, find.byKey(const ValueKey('erc-save')));

    expect(care.orders.single, (
      visit: 6,
      type: 'Imaging',
      description: 'Synthetic chest X-ray',
      by: null,
    ));
    expect(find.text('Order added'), findsOneWidget);
  });

  testWidgets('a medicine needs name, dose and frequency', (tester) async {
    final care = await openVisit(tester);

    await tapVisible(tester, find.byKey(const Key('er-add-medicine')));
    await typeInto(tester, 'erc-med-name', 'Synthetic Paracetamol');
    await tapVisible(tester, find.byKey(const ValueKey('erc-save')));
    expect(
      find.text('Enter the medicine, dose and frequency.'),
      findsOneWidget,
    );

    await typeInto(tester, 'erc-med-dose', '1 g');
    await typeInto(tester, 'erc-med-frequency', 'Q8H');
    await tapVisible(tester, find.byKey(const ValueKey('erc-save')));

    expect(care.medications.single.draft.toJson(), {
      'name': 'Synthetic Paracetamol',
      'dose': '1 g',
      'route': 'IV',
      'frequency': 'Q8H',
      'duration': '',
      'prescribed_by': null,
    });
    expect(find.text('Medication prescribed'), findsOneWidget);
  });

  testWidgets('a prescribed medicine is marked received and given', (
    tester,
  ) async {
    final care = await openVisit(tester);
    await tapVisible(tester, find.byKey(const ValueKey('er-give-7')));
    expect(care.given.single, (visit: 6, medication: 7));
    expect(
      find.text('Synthetic Ondansetron marked as received and given.'),
      findsOneWidget,
    );
  });

  testWidgets('the charge slip lists what was charged', (tester) async {
    await openVisit(tester);
    await tapVisible(tester, find.byKey(const Key('er-charge-slip')));
    expect(find.text('Order: Synthetic CBC'), findsOneWidget);
    expect(
      find.text('Prices are applied when the bill is made in Billing.'),
      findsOneWidget,
    );
  });

  testWidgets('a held bed is released after confirming', (tester) async {
    final beds = FakeIpdBedsRepository();
    await pumpApp(
      tester,
      testServices(
        session: session('Nurse', nursePermissions),
        ipd: FakeIpdRepository(
          admissionList: const [
            IpdAdmission(
              id: 4,
              status: AdmissionStatus.admitted,
              patientName: 'Bed Holder',
              currentBed: BedAllocationRecord(
                id: 1,
                isActive: true,
                place: BedPlace(ward: 'General', room: 'G2', bed: 'G2-1'),
              ),
            ),
          ],
        ),
        ipdBeds: beds,
      ),
      location: '/ipd/4',
    );
    await tapVisible(tester, find.byKey(const Key('ipd-release-bed')));
    expect(find.textContaining('held by Bed Holder?'), findsOneWidget);
    await tapVisible(tester, find.text('Release bed').last);
    expect(beds.released, [4]);
    expect(find.text('Bed released'), findsOneWidget);
  });

  testWidgets('the new sheets lay out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openVisit(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'visit $size ×$scale');
      await tapVisible(tester, find.byKey(const Key('er-add-medicine')));
      expect(tester.takeException(), isNull, reason: 'med $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
