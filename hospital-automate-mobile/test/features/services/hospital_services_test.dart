import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/services/data/hospital_services_repository.dart';

import '../../support/test_app.dart';
import '../laboratory/lab_logic_test.dart' show roleSession;

// /services, web parity (HospitalServices.jsx, ResourcePanel.jsx,
// serviceConfigs.js). Synthetic data only.

final rows = <String, List<ServiceRow>>{
  'ot-bookings': [
    {
      'id': 5,
      'status': 'Scheduled',
      'scheduled_start': '2026-12-01T04:30:00Z',
      'theatre_name': 'Synthetic OT 1',
      'patient_name': 'Test Patient Ot',
      'procedure_name': 'Synthetic appendectomy',
      'surgeon_name': 'Dr Synthetic',
    },
  ],
  'theatres': [
    {'id': 1, 'name': 'Synthetic OT 1', 'is_active': true},
  ],
  'ambulance-trips': [
    {
      'id': 8,
      'status': 'Requested',
      'caller_name': 'Synthetic Caller',
      'pickup': 'Synthetic Street',
      'destination': 'Hospital',
    },
  ],
  'ambulances': [
    {'id': 2, 'vehicle_number': 'SYN-01', 'kind': 'ALS', 'status': 'Available'},
    {'id': 3, 'vehicle_number': 'SYN-02', 'kind': 'BLS', 'status': 'On trip'},
  ],
  'templates': [
    {'id': 4, 'name': 'Synthetic advice', 'kind': 'Letter', 'body': 'x' * 200},
  ],
};

Future<FakeHospitalServicesRepository> openServices(
  WidgetTester tester, {
  String role = 'Doctor',
  Size size = phoneSize,
}) async {
  final repo = FakeHospitalServicesRepository(rows: rows);
  await pumpApp(
    tester,
    testServices(
      session: roleSession(role, {'Dashboard.View'}),
      hospitalServices: repo,
    ),
    size: size,
    location: '/services',
  );
  return repo;
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> typeInto(WidgetTester tester, String name, String text) async {
  final field = find.descendant(
    of: find.byKey(ValueKey('sv-field-$name')),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tabs follow the role', (tester) async {
    await openServices(tester, role: 'Receptionist');
    for (final id in ['ambulance', 'leave', 'feedback']) {
      expect(find.byKey(ValueKey('sv-tab-$id')), findsOneWidget);
    }
    for (final id in ['ot', 'mortuary', 'cssd', 'laundry', 'templates']) {
      expect(find.byKey(ValueKey('sv-tab-$id')), findsNothing);
    }
    // The first allowed tab opens.
    expect(find.text('Caller: Synthetic Caller'), findsOneWidget);
  });

  testWidgets('a booking starts at once; cancelling needs a reason', (
    tester,
  ) async {
    final repo = await openServices(tester);
    expect(find.text('Theatre: Synthetic OT 1'), findsOneWidget);
    expect(find.text('In use: Yes'), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('sv-ot-bookings-start-5')),
    );
    expect(repo.actions.single, (
      resource: 'ot-bookings',
      id: 5,
      verb: 'start',
      body: const <String, Object?>{},
    ));
    expect(find.text('Saved.'), findsOneWidget);

    await tapVisible(
      tester,
      find.byKey(const ValueKey('sv-ot-bookings-cancel-5')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('sv-save')));
    expect(find.text('Fill in Reason.'), findsOneWidget);
    await typeInto(tester, 'reason', 'Synthetic patient unfit');
    await tapVisible(tester, find.byKey(const ValueKey('sv-save')));
    expect(repo.actions.last.verb, 'cancel');
    expect(repo.actions.last.body, {'reason': 'Synthetic patient unfit'});
  });

  testWidgets('a nurse sees bookings but neither books nor cancels', (
    tester,
  ) async {
    await openServices(tester, role: 'Nurse');
    expect(find.byKey(const ValueKey('sv-create-ot-bookings')), findsNothing);
    expect(find.byKey(const ValueKey('sv-ot-bookings-cancel-5')), findsNothing);
    expect(
      find.byKey(const ValueKey('sv-ot-bookings-start-5')),
      findsOneWidget,
    );
  });

  testWidgets('a call needs its fields; dispatch offers free ambulances', (
    tester,
  ) async {
    final repo = await openServices(tester, role: 'Receptionist');

    await tapVisible(
      tester,
      find.byKey(const ValueKey('sv-create-ambulance-trips')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('sv-save')));
    expect(find.text('Fill in Caller name.'), findsOneWidget);
    await typeInto(tester, 'caller_name', 'Synthetic Caller Two');
    await typeInto(tester, 'caller_phone', '9000000001');
    await typeInto(tester, 'pickup', 'Synthetic Lane');
    await typeInto(tester, 'destination', 'Hospital');
    await tapVisible(tester, find.byKey(const ValueKey('sv-save')));
    expect(repo.created.single.resource, 'ambulance-trips');
    expect(repo.created.single.body, {
      'caller_name': 'Synthetic Caller Two',
      'caller_phone': '9000000001',
      'pickup': 'Synthetic Lane',
      'destination': 'Hospital',
    });

    await tapVisible(
      tester,
      find.byKey(const ValueKey('sv-ambulance-trips-dispatch_trip-8')),
    );
    await tapVisible(tester, find.byKey(const ValueKey('sv-field-ambulance')));
    expect(find.text('SYN-02 · BLS'), findsNothing);
    await tester.tap(find.text('SYN-01 · ALS').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'crew', 'Synthetic crew');
    await tapVisible(tester, find.byKey(const ValueKey('sv-save')));
    expect(repo.actions.single.verb, 'dispatch_trip');
    expect(repo.actions.single.body, {
      'ambulance': 2,
      'crew': 'Synthetic crew',
    });
  });

  testWidgets('choices are shown translated and long text is cut', (
    tester,
  ) async {
    await openServices(tester);
    await tapVisible(tester, find.byKey(const ValueKey('sv-tab-templates')));
    expect(find.text('Kind: Letter'), findsOneWidget);
    expect(find.text('Text: ${'x' * 120}…'), findsOneWidget);
  });

  testWidgets('the page and form lay out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openServices(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'page $size ×$scale');
      await tapVisible(
        tester,
        find.byKey(const ValueKey('sv-create-ot-bookings')),
      );
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
