import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/bloodbank/data/blood_bank_repository.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';
import 'package:hms_mobile/features/doctor/ui/doctor_ui.dart' show today;

import '../../support/test_app.dart';
import '../laboratory/lab_logic_test.dart' show roleSession;

// /blood-bank, web parity (src/pages/BloodBank.jsx). Synthetic data only.

final lots = [
  BloodLot(
    id: 1,
    bloodGroup: 'A+',
    component: 'Whole Blood',
    units: 4,
    expiryDate: today().add(const Duration(days: 3)),
  ),
  BloodLot(
    id: 2,
    bloodGroup: 'O-',
    component: 'Platelets',
    units: 6,
    expiryDate: today().add(const Duration(days: 30)),
  ),
  BloodLot(
    id: 3,
    bloodGroup: 'B+',
    component: 'Whole Blood',
    units: 2,
    expiryDate: today().subtract(const Duration(days: 2)),
  ),
];

const requested = BloodRequest(
  id: 11,
  patientId: 41,
  patientName: 'Test Patient Blood',
  bloodGroup: 'A+',
  component: 'Whole Blood',
  units: 2,
  status: 'Requested',
);

const approved = BloodRequest(
  id: 12,
  patientId: 42,
  patientName: 'Test Patient Other',
  bloodGroup: 'O-',
  component: 'Platelets',
  units: 1,
  status: 'Approved',
);

Future<FakeBloodBankRepository> openBloodBank(
  WidgetTester tester, {
  Size size = phoneSize,
}) async {
  final repo = FakeBloodBankRepository(
    lots: lots,
    requests: const [requested, approved],
  );
  await pumpApp(
    tester,
    testServices(
      session: roleSession('Blood Bank Staff', {
        'Dashboard.View',
        'BloodBank.View',
      }),
      billing: FakeBillingRepository(
        patients: const [PatientSummary(id: 41, name: 'Test Patient Blood')],
      ),
      bloodBank: repo,
    ),
    size: size,
    location: '/blood-bank',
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
  await tester.ensureVisible(field.first);
  await tester.enterText(field.first, text);
  await tester.pumpAndSettle();
}

Finder inGroup(String group, String text) => find.descendant(
  of: find.byKey(ValueKey('bb-group-$group')),
  matching: find.text(text),
);

void main() {
  testWidgets('stock is summed per group and flags expiring or empty groups', (
    tester,
  ) async {
    await openBloodBank(tester);
    expect(inGroup('A+', '4'), findsOneWidget);
    expect(inGroup('A+', 'Expiring soon'), findsOneWidget);
    expect(inGroup('O-', 'units'), findsOneWidget);
    expect(inGroup('AB+', 'None in stock'), findsOneWidget);
    expect(find.text('Requests · 2 open'), findsOneWidget);
    expect(find.textContaining('(expired)'), findsOneWidget);
  });

  testWidgets('a new request needs a patient, a group and units', (
    tester,
  ) async {
    final repo = await openBloodBank(tester);

    await tapVisible(tester, find.byKey(const ValueKey('bb-new')));
    await tapVisible(tester, find.byKey(const ValueKey('bb-save')));
    expect(
      find.text(
        'Choose the patient and blood group and enter at least 1 unit.',
      ),
      findsOneWidget,
    );

    await typeInto(tester, 'bb-patient', 'Test');
    await tapVisible(tester, find.text('Test Patient Blood').last);
    await tapVisible(tester, find.byKey(const ValueKey('bb-group')));
    await tester.tap(find.text('B-').last);
    await tester.pumpAndSettle();
    await typeInto(tester, 'bb-units', '3');
    await tapVisible(tester, find.byKey(const ValueKey('bb-component')));
    await tester.tap(find.text('Fresh Frozen Plasma').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('bb-save')));

    final saved = repo.saved.single;
    expect(saved.id, isNull);
    expect(saved.draft.toJson(1), {
      'hospital': 1,
      'patient': 41,
      'blood_group': 'B-',
      'component': 'Fresh Frozen Plasma',
      'units': 3,
    });
    expect(find.text('Blood request created'), findsOneWidget);
  });

  testWidgets('approve then issue, each after confirming', (tester) async {
    final repo = await openBloodBank(tester);
    expect(find.byKey(const ValueKey('bb-issue-11')), findsNothing);
    expect(find.byKey(const ValueKey('bb-approve-12')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('bb-approve-11')));
    expect(
      find.textContaining('Stock is checked but not yet deducted.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Approve').last);
    expect(repo.actions.single, (11, BloodAction.approve));
    expect(find.text('Request approved'), findsOneWidget);

    await tapVisible(tester, find.byKey(const ValueKey('bb-issue-12')));
    expect(
      find.textContaining('This deducts the units from stock.'),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Issue').last);
    expect(repo.actions.last, (12, BloodAction.issue));
    expect(find.text('Blood issued and stock updated'), findsOneWidget);
  });

  testWidgets('a request is rejected, edited or deleted', (tester) async {
    final repo = await openBloodBank(tester);

    await tapVisible(tester, find.byKey(const ValueKey('bb-edit-11')));
    expect(find.text('Edit blood request'), findsOneWidget);
    await typeInto(tester, 'bb-units', '4');
    await tapVisible(tester, find.byKey(const ValueKey('bb-save')));
    expect(repo.saved.single.id, 11);
    expect(repo.saved.single.draft.units, 4);
    expect(repo.saved.single.draft.bloodGroup, 'A+');

    await tapVisible(tester, find.byKey(const ValueKey('bb-reject-11')));
    await tapVisible(tester, find.text('Reject').last);
    expect(repo.actions.single, (11, BloodAction.reject));
    expect(find.byKey(const ValueKey('bb-delete-11')), findsNothing);
  });

  testWidgets('a requested one is deleted after confirming', (tester) async {
    final repo = await openBloodBank(tester);
    await tapVisible(tester, find.byKey(const ValueKey('bb-delete-11')));
    expect(
      find.text(
        'Delete the request for Test Patient Blood? This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tapVisible(tester, find.text('Delete').last);
    expect(repo.deleted, [11]);
    expect(find.text('Blood request deleted'), findsOneWidget);
  });

  testWidgets('the page and form lay out at the standards', (tester) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openBloodBank(tester, size: size);
      expect(tester.takeException(), isNull, reason: 'page $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('bb-new')));
      expect(tester.takeException(), isNull, reason: 'form $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
