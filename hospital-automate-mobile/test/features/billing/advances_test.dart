import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/billing/data/billing_extras.dart';
import 'package:hms_mobile/features/doctor/data/doctor_models.dart';

import '../../support/test_app.dart';
import 'billing_screens_test.dart'
    show billingStaff, billingStats, openInvoice, receptionist, unpaidInvoice;

// Billing "Advance payments" card (web AdvancePayments.jsx). Synthetic data.

final account = AdvanceAccount(
  id: 5,
  patientId: 41,
  patientName: 'Test Patient',
  balance: 800,
  moves: [
    AdvanceMove(
      id: 1,
      kind: 'deposit',
      amount: 800,
      receiptNumber: 'ADV-SYN-1',
      createdByName: 'Synthetic Clerk',
      createdAt: DateTime.utc(2026, 11, 2, 5),
    ),
  ],
);

const emptyAccount = AdvanceAccount(
  id: 6,
  patientId: 42,
  patientName: 'Test Patient Spent',
  balance: 0,
);

Future<FakeBillingExtrasRepository> openAdvances(
  WidgetTester tester, {
  SessionState? session,
  Size size = phoneSize,
}) async {
  final extras = FakeBillingExtrasRepository(accounts: [account, emptyAccount]);
  await pumpApp(
    tester,
    testServices(
      session: session ?? billingStaff(),
      billing: FakeBillingRepository(
        invoices: [openInvoice(), unpaidInvoice()],
        patients: const [PatientSummary(id: 41, name: 'Test Patient')],
      ),
      dashboard: FakeDashboardRepository(stats: billingStats),
      billingExtras: extras,
    ),
    size: size,
    location: '/billing',
  );
  return extras;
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

Future<void> choose(WidgetTester tester, String key, Finder option) async {
  await tapVisible(tester, find.byKey(ValueKey(key)));
  await tester.tap(option.last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an advance is received for a chosen patient', (tester) async {
    final extras = await openAdvances(tester);

    await tapVisible(tester, find.byKey(const ValueKey('adv-receive')));
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));
    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);

    await typeInto(tester, 'adv-amount', '500');
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));
    expect(find.text('Choose the patient.'), findsOneWidget);

    await typeInto(tester, 'adv-patient', 'Test');
    await tapVisible(tester, find.text('Test Patient').last);
    await choose(tester, 'adv-method', find.text('UPI'));
    await typeInto(tester, 'adv-text', 'SYN-UPI-9');
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));

    final deposit = extras.deposits.single;
    expect(
      (deposit.patientId, deposit.amount, deposit.method, deposit.reference),
      (41, '500.00', 'UPI', 'SYN-UPI-9'),
    );
    expect(deposit.idempotencyKey, isNotEmpty);
    expect(find.text('Advance received.'), findsOneWidget);
  });

  testWidgets('an advance is adjusted against an unpaid bill', (tester) async {
    final extras = await openAdvances(tester);
    expect(find.byKey(const ValueKey('adv-adjust-6')), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('adv-adjust-5')));
    await typeInto(tester, 'adv-amount', '300');
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));
    expect(find.text('Choose the bill.'), findsOneWidget);

    await choose(tester, 'adv-bill', find.textContaining('INV/26-27/000013'));
    expect(find.textContaining('Due on this bill:'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));

    final applied = extras.applications.single;
    expect((applied.invoiceId, applied.amount), (13, '300.00'));
    expect(find.text('Advance adjusted against the bill.'), findsOneWidget);
  });

  testWidgets('billing staff refund with a reason; the desk cannot', (
    tester,
  ) async {
    await openAdvances(tester, session: receptionist());
    expect(find.byKey(const ValueKey('adv-adjust-5')), findsOneWidget);
    expect(find.byKey(const ValueKey('adv-refund-5')), findsNothing);

    final extras = await openAdvances(tester);
    await tapVisible(tester, find.byKey(const ValueKey('adv-refund-5')));
    await typeInto(tester, 'adv-amount', '200');
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));
    expect(find.text('Enter the reason for the refund.'), findsOneWidget);

    await typeInto(tester, 'adv-text', 'Synthetic discharge');
    await tapVisible(tester, find.byKey(const ValueKey('adv-save')));
    final refund = extras.refunds.single;
    expect(
      (refund.accountId, refund.amount, refund.method, refund.reason),
      (5, '200.00', 'Cash', 'Synthetic discharge'),
    );
    expect(find.text('Advance refunded.'), findsOneWidget);
  });

  testWidgets('an account opens to show its ledger', (tester) async {
    await openAdvances(tester);
    expect(find.text('Deposit'), findsNothing);

    await tapVisible(tester, find.byKey(const ValueKey('adv-toggle-5')));
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.textContaining('ADV-SYN-1'), findsOneWidget);
    expect(find.textContaining('Synthetic Clerk'), findsOneWidget);
  });

  testWidgets('the card and its dialogs lay out at the standards', (
    tester,
  ) async {
    for (final (size, scale) in [(phoneSize, 2.0), (smallPhoneSize, 1.0)]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await openAdvances(tester, size: size);
      await tapVisible(tester, find.byKey(const ValueKey('adv-toggle-5')));
      expect(tester.takeException(), isNull, reason: 'card $size ×$scale');
      await tapVisible(tester, find.byKey(const ValueKey('adv-adjust-5')));
      expect(tester.takeException(), isNull, reason: 'adjust $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
      await tapVisible(tester, find.byKey(const ValueKey('adv-receive')));
      expect(tester.takeException(), isNull, reason: 'receive $size ×$scale');
      await tapVisible(tester, find.text('Cancel').last);
    }
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
}
