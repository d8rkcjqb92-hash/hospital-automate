import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/features/emergency/data/emergency_models.dart';
import 'package:hms_mobile/features/patient/data/appointment_models.dart';

import '../../support/fake_reception_repository.dart';
import '../../support/role_permissions.dart';
import '../../support/test_app.dart';

// The front desk's /appointments, web parity (src/pages/Appointments.jsx).
// Synthetic data only.

final day = DateUtils.dateOnly(DateTime.now());

Appointment booking(
  int id,
  String patient, {
  DateTime? on,
  String status = AppointmentStatus.scheduled,
  String doctor = 'Dr Rao',
  String contact = '',
  String time = '10:00',
}) => Appointment(
  id: id,
  status: status,
  patientId: id + 100,
  patientName: patient,
  date: on ?? day,
  time: time,
  doctorName: doctor,
  doctorId: doctor == 'Dr Rao' ? 3 : 4,
  contact: contact,
  village: 'Synthetic Village',
  reason: 'Synthetic fever',
);

const doctors = [
  DoctorOption(id: 3, name: 'Dr Rao'),
  DoctorOption(id: 4, name: 'Dr Iyer'),
];

Future<FakeReceptionRepository> openAppointments(
  WidgetTester tester, {
  List<Appointment> rows = const [],
  List<PatientSummary> patients = const [],
  FakeReceptionRepository? reception,
  Size? size,
}) async {
  final repo = reception ?? (FakeReceptionRepository()..doctorRows = doctors);
  await pumpApp(
    tester,
    testServices(
      session: staffSession(
        role: 'Receptionist',
        permissions: receptionistPermissions,
      ),
      doctor: FakeDoctorRepository(appointmentRows: rows, patients: patients),
      reception: repo,
    ),
    size: size ?? phoneSize,
    location: '/appointments',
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

Future<void> fillBooking(
  WidgetTester tester, {
  String name = 'Synthetic Asha',
  String contact = '9876500001',
}) async {
  await typeInto(tester, 'appt-patient', name);
  await typeInto(tester, 'appt-contact', contact);
  await typeInto(tester, 'appt-village', 'Synthetic Village');
  await tapVisible(tester, find.byKey(const ValueKey('appt-doctor')));
  await tester.tap(find.text('Dr Rao').last);
  await tester.pumpAndSettle();
  await typeInto(tester, 'appt-time', '10:30');
  await typeInto(tester, 'appt-reason', 'Synthetic fever');
}

void main() {
  group('list and filters', () {
    final rows = [
      booking(21, 'Synthetic Asha', contact: '9876500001'),
      booking(
        22,
        'Synthetic Bina',
        doctor: 'Dr Iyer',
        status: AppointmentStatus.cancelled,
      ),
    ];

    testWidgets('each row shows its reference; search finds phone or ID', (
      tester,
    ) async {
      await openAppointments(tester, rows: rows);

      expect(find.textContaining('A021'), findsOneWidget);
      await typeInto(tester, 'appt-search', '00001');
      expect(find.text('Synthetic Asha'), findsOneWidget);
      expect(find.text('Synthetic Bina'), findsNothing);

      await typeInto(tester, 'appt-search', 'a022');
      expect(find.text('Synthetic Bina'), findsOneWidget);
      expect(find.text('Synthetic Asha'), findsNothing);
      expect(find.text('Showing 1 of 2 appointments'), findsOneWidget);
    });

    testWidgets('status and doctor filters narrow the list', (tester) async {
      await openAppointments(tester, rows: rows);

      await tapVisible(tester, find.byKey(const ValueKey('appt-status')));
      await tester.tap(find.text('Cancelled (1)').last);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic Bina'), findsOneWidget);
      expect(find.text('Synthetic Asha'), findsNothing);

      await tapVisible(tester, find.byKey(const ValueKey('appt-status')));
      await tester.tap(find.text('All (2)').last);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.byKey(const ValueKey('appt-doctor-filter')),
      );
      await tester.tap(find.text('Dr Rao').last);
      await tester.pumpAndSettle();
      expect(find.text('Synthetic Asha'), findsOneWidget);
      expect(find.text('Synthetic Bina'), findsNothing);
    });

    testWidgets('All dates and Upcoming reach beyond the chosen day', (
      tester,
    ) async {
      await openAppointments(
        tester,
        rows: [
          booking(21, 'Synthetic Today'),
          booking(
            23,
            'Synthetic Tomorrow',
            on: day.add(const Duration(days: 1)),
          ),
          booking(
            24,
            'Synthetic Yesterday',
            on: day.subtract(const Duration(days: 1)),
            status: AppointmentStatus.completed,
          ),
        ],
      );

      expect(find.text('Synthetic Tomorrow'), findsNothing);
      await tapVisible(tester, find.text('All dates'));
      expect(find.text('Synthetic Tomorrow'), findsOneWidget);
      expect(find.text('Synthetic Yesterday'), findsOneWidget);

      await tapVisible(tester, find.text('Upcoming'));
      expect(find.text('Synthetic Tomorrow'), findsOneWidget);
      expect(find.text('Synthetic Yesterday'), findsNothing);
    });
  });

  group('booking', () {
    testWidgets('books for the patient whose name and phone match', (
      tester,
    ) async {
      final repo = await openAppointments(
        tester,
        patients: const [
          PatientSummary(id: 7, name: 'Synthetic Asha', phone: '9123400000'),
          PatientSummary(id: 2, name: 'Synthetic Asha', phone: '9876500001'),
        ],
      );

      await tapVisible(tester, find.text('New appointment'));
      await fillBooking(tester);
      await tapVisible(tester, find.text('Book appointment'));

      final sent = repo.saved.single;
      expect(sent.id, isNull);
      expect(sent.draft.patientId, 2);
      expect(sent.draft.doctorId, 3);
      expect(sent.draft.date, day);
      expect(sent.draft.time, '10:30');
      expect(sent.draft.toJson(7), containsPair('contact', '9876500001'));
      expect(repo.createdPatients, isEmpty);
      expect(find.text('Appointment booked.'), findsOneWidget);
    });

    testWidgets('a name nobody has gets a minimal patient record', (
      tester,
    ) async {
      final repo = await openAppointments(tester);

      await tapVisible(tester, find.text('New appointment'));
      await fillBooking(tester, name: 'Synthetic New');
      await tapVisible(tester, find.text('Book appointment'));

      expect(repo.createdPatients.single, ('Synthetic New', '9876500001', 7));
      expect(repo.saved.single.draft.patientId, 60);
    });

    testWidgets('a contact that is not 10 digits is refused', (tester) async {
      final repo = await openAppointments(tester);

      await tapVisible(tester, find.text('New appointment'));
      await fillBooking(tester, contact: '98765');
      await tapVisible(tester, find.text('Book appointment'));

      expect(repo.saved, isEmpty);
      expect(
        find.text('Please enter a valid 10 digit contact number.'),
        findsOneWidget,
      );
    });

    testWidgets('a hospital without doctors cannot book', (tester) async {
      final repo = await openAppointments(
        tester,
        reception: FakeReceptionRepository(),
      );

      await tapVisible(tester, find.text('New appointment'));

      expect(find.text('No doctors registered'), findsOneWidget);
      await tapVisible(tester, find.text('Book appointment'));
      expect(repo.saved, isEmpty);
    });
  });

  group('details, edit, cancel and delete', () {
    testWidgets('editing keeps the status and saves the change', (
      tester,
    ) async {
      final repo = await openAppointments(
        tester,
        rows: [booking(21, 'Synthetic Asha', contact: '9876500001')],
        patients: const [
          PatientSummary(id: 121, name: 'Synthetic Asha', phone: '9876500001'),
        ],
      );

      await tapVisible(tester, find.text('Synthetic Asha'));
      expect(find.text('Appointment details'), findsOneWidget);
      await tapVisible(tester, find.text('Edit'));
      expect(find.text('Edit appointment A021'), findsOneWidget);
      await typeInto(tester, 'appt-reason', 'Synthetic follow-up');
      await tapVisible(tester, find.text('Save changes'));

      final sent = repo.saved.single;
      expect(sent.id, 21);
      expect(sent.status, AppointmentStatus.scheduled);
      expect(sent.draft.reason, 'Synthetic follow-up');
      expect(sent.draft.doctorId, 3);
      expect(find.text('Appointment updated.'), findsOneWidget);
    });

    testWidgets('cancelling asks first, then cancels', (tester) async {
      final repo = await openAppointments(
        tester,
        rows: [booking(21, 'Synthetic Asha')],
      );

      await tapVisible(tester, find.text('Synthetic Asha'));
      await tapVisible(tester, find.text('Cancel appointment'));
      expect(find.text('Cancel appointment?'), findsOneWidget);
      await tapVisible(tester, find.text('Cancel appointment').last);

      expect(repo.cancelled, [21]);
      expect(find.text('Appointment cancelled.'), findsOneWidget);
    });

    testWidgets('deleting asks first; Keep changes nothing', (tester) async {
      final repo = await openAppointments(
        tester,
        rows: [booking(21, 'Synthetic Asha')],
      );

      await tapVisible(tester, find.text('Synthetic Asha'));
      await tapVisible(tester, find.text('Delete'));
      expect(find.textContaining('It cannot be undone.'), findsOneWidget);
      await tapVisible(tester, find.text('Keep'));
      expect(repo.deleted, isEmpty);

      await tapVisible(tester, find.text('Synthetic Asha'));
      await tapVisible(tester, find.text('Delete'));
      await tapVisible(tester, find.text('Delete').last);
      expect(repo.deleted, [21]);
      expect(find.text('Appointment deleted.'), findsOneWidget);
    });

    testWidgets('a closed booking offers no edit or cancel', (tester) async {
      await openAppointments(
        tester,
        rows: [
          booking(21, 'Synthetic Asha', status: AppointmentStatus.completed),
        ],
      );

      await tapVisible(tester, find.text('Synthetic Asha'));

      expect(find.text('Edit'), findsNothing);
      expect(find.text('Cancel appointment'), findsNothing);
      expect(find.text('Delete'), findsOneWidget);
    });
  });

  testWidgets('the page and its form lay out at the suite standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openAppointments(
        tester,
        rows: [booking(21, 'Synthetic Asha', contact: '9876500001')],
        size: size,
      );
      expect(tester.takeException(), isNull, reason: 'list $size ×$scale');
      await tapVisible(tester, find.text('Synthetic Asha'));
      expect(tester.takeException(), isNull, reason: 'details $size ×$scale');
      await tapVisible(tester, find.text('Edit'));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
