import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/patient/data/consent_repository.dart';

import '../../support/test_app.dart';

// Web parity: src/pages/patient/PatientConsent.jsx. Synthetic data only.

const _treatment = ConsentForm(
  id: 'general-treatment',
  name: 'General Treatment Consent',
  version: '1.0',
  required: true,
  description: 'Consent for general medical treatment.',
);
const _surgery = ConsentForm(
  id: 'surgery',
  name: 'Surgical Procedure Consent',
  version: '1.0',
);

FakeConsentRepository _repo({
  List<ConsentRecord> records = const [],
  List<RecordShare> shares = const [],
  List<FamilyGrant> family = const [],
}) => FakeConsentRepository(
  formRows: const [_treatment, _surgery],
  recordRows: records,
  shareRows: shares,
  hospitalRows: const [DirectoryHospital(id: 9, name: 'Other City Hospital')],
  familyRows: family,
);

Future<FakeConsentRepository> _open(
  WidgetTester tester, {
  FakeConsentRepository? repo,
  AccountType accountType = AccountType.patient,
}) async {
  final consent = repo ?? _repo();
  await pumpApp(
    tester,
    testServices(
      session: patientSession(accountType: accountType),
      consent: consent,
    ),
    location: '/patient/consent',
  );
  return consent;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

void main() {
  testWidgets('the page replaces the placeholder and lists the forms', (
    tester,
  ) async {
    await _open(tester);

    expect(find.textContaining('not in the mobile app'), findsNothing);
    expect(find.text('Consent and sharing'), findsOneWidget);
    expect(find.text('General Treatment Consent'), findsOneWidget);
    expect(find.text('Version 1.0 · Required'), findsOneWidget);
    expect(find.text('Not Signed'), findsNWidgets(2));
  });

  testWidgets('signing needs a typed name and the agreement box', (
    tester,
  ) async {
    final repo = await _open(tester);

    await _tap(tester, find.byKey(const Key('consent-sign-general-treatment')));
    final submit = find.byKey(const Key('consent-sign-submit'));
    await _tap(tester, submit);
    expect(repo.signed, isEmpty);

    await _type(tester, 'consent-signature', 'Test Patient');
    await _tap(tester, find.byKey(const Key('consent-agree')));
    await _tap(tester, submit);

    expect(repo.signed.single, ('general-treatment', 'Test Patient'));
    expect(find.text('Signed: General Treatment Consent'), findsOneWidget);
    expect(
      find.byKey(const Key('consent-withdraw-general-treatment')),
      findsOneWidget,
    );
  });

  testWidgets('withdrawing asks first, then withdraws', (tester) async {
    final repo = await _open(
      tester,
      repo: _repo(
        records: const [
          ConsentRecord(
            id: 5,
            form: 'general-treatment',
            formName: 'General Treatment Consent',
            isActive: true,
            signedName: 'Test Patient',
          ),
        ],
      ),
    );

    await _tap(
      tester,
      find.byKey(const Key('consent-withdraw-general-treatment')),
    );
    expect(
      find.text('Withdraw your consent for "General Treatment Consent"?'),
      findsOneWidget,
    );
    await _tap(tester, find.text('Withdraw').last);

    expect(repo.withdrawn, [5]);
    expect(
      find.text('Consent withdrawn: General Treatment Consent'),
      findsOneWidget,
    );
  });

  testWidgets('sharing needs a hospital and a reason, then shares', (
    tester,
  ) async {
    final repo = await _open(tester);

    await _tap(tester, find.byKey(const Key('share-submit')));
    expect(
      find.text(
        'Choose a hospital, at least one record type, and the reason for '
        'sharing.',
      ),
      findsOneWidget,
    );
    expect(repo.shared, isEmpty);

    await _tap(tester, find.byKey(const Key('share-hospital')));
    await _tap(tester, find.text('Other City Hospital').last);
    await _tap(tester, find.byKey(const Key('share-scope-prescriptions')));
    await _type(tester, 'share-purpose', 'Second opinion');
    await _tap(tester, find.byKey(const Key('share-submit')));

    final sent = repo.shared.single;
    expect(sent['recipient_hospital'], 9);
    expect(sent['scope'], ['diagnoses', 'prescriptions']);
    expect(sent['purpose'], 'Second opinion');
    expect(
      find.text('Records shared. You can stop sharing at any time.'),
      findsOneWidget,
    );
    expect(find.textContaining('Other City Hospital · Active'), findsOneWidget);
  });

  testWidgets('a share can be stopped after a confirmation', (tester) async {
    final repo = await _open(
      tester,
      repo: _repo(
        shares: const [
          RecordShare(
            id: 3,
            scope: ['diagnoses'],
            isActive: true,
            recipientHospitalName: 'Other City Hospital',
            purpose: 'Second opinion',
            accessCount: 2,
          ),
        ],
      ),
    );

    expect(find.textContaining('opened 2 time(s)'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('share-stop-3')));
    await _tap(tester, find.text('Stop Sharing').last);

    expect(repo.stopped, [3]);
    expect(
      find.text('Sharing with Other City Hospital stopped.'),
      findsOneWidget,
    );
  });

  testWidgets('a data request is sent and its answer date shown', (
    tester,
  ) async {
    final repo = await _open(tester);

    expect(find.text('Answers within 30 days.'), findsOneWidget);
    await _type(tester, 'rights-details', 'Please send my records');
    await _tap(tester, find.byKey(const Key('rights-send')));

    expect(repo.asked.single, (7, 'access', 'Please send my records'));
    expect(find.textContaining('Request sent.'), findsOneWidget);
  });

  testWidgets('a contact choice is saved', (tester) async {
    final repo = await _open(tester);

    await _tap(tester, find.byKey(const Key('contact-email')));

    expect(repo.choiceChanges, [('email', true)]);
  });

  testWidgets('family access checks the number, gives and removes access', (
    tester,
  ) async {
    final repo = await _open(tester);

    await _type(tester, 'family-name', 'Ravi Kumar');
    await _type(tester, 'family-relationship', 'Son');
    await _type(tester, 'family-phone', '98765');
    await _tap(tester, find.byKey(const Key('family-give')));
    expect(
      find.text("Enter the family member's 10-digit mobile number."),
      findsOneWidget,
    );
    expect(repo.familyRows, isEmpty);

    await _type(tester, 'family-phone', '9876543210');
    await _tap(tester, find.byKey(const Key('family-give')));
    expect(
      find.text(
        'Ravi Kumar can now sign in with +91 9876543210 and view your '
        'records.',
      ),
      findsOneWidget,
    );

    await _tap(tester, find.byKey(const Key('family-remove-400')));
    await _tap(tester, find.text('Remove access').last);
    expect(repo.removedFamily, [400]);
    expect(find.text('Ravi Kumar no longer has access.'), findsOneWidget);
  });

  testWidgets('a family member reads the page but changes nothing', (
    tester,
  ) async {
    await _open(tester, accountType: AccountType.proxy);

    expect(
      find.text(
        'Family members can view this page but not sign, share or manage '
        'access.',
      ),
      findsOneWidget,
    );
    expect(find.text('General Treatment Consent'), findsOneWidget);
    expect(
      find.byKey(const Key('consent-sign-general-treatment')),
      findsNothing,
    );
    expect(find.byKey(const Key('share-submit')), findsNothing);
    expect(find.byKey(const Key('consent-family')), findsNothing);
    expect(find.byKey(const Key('consent-contact')), findsNothing);
    expect(find.byKey(const Key('consent-rights')), findsNothing);
  });
}
