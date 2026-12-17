import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/navigation/sidebar.dart';

import '../../support/test_app.dart';

/// The sidebar matches src/components/Sidebar.jsx and PatientLayout.jsx.
void main() {
  Finder inSidebar(Finder finder) =>
      find.descendant(of: find.byType(Sidebar), matching: finder);

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
  }

  testWidgets('the drawer is min(288, 85%) wide and shows emoji icons', (
    tester,
  ) async {
    await pumpApp(tester, testServices());
    await openDrawer(tester);

    expect(tester.getSize(find.byType(Sidebar)).width, 288);
    expect(inSidebar(find.text('🧑‍🤝‍🧑')), findsOneWidget);
    expect(inSidebar(find.text('Not signed in · Sign in')), findsOneWidget);
  });

  testWidgets('staff see their role and what it covers in the footer', (
    tester,
  ) async {
    await pumpApp(tester, testServices(session: staffSession()));
    await openDrawer(tester);

    expect(inSidebar(find.text('Signed in as Admin')), findsOneWidget);
    expect(
      inSidebar(
        find.text('Full system access to all modules and administration'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a patient sees the portal menu and hospital, with no footer', (
    tester,
  ) async {
    await pumpApp(tester, testServices(session: patientSession()));
    await openDrawer(tester);

    expect(inSidebar(find.text('🏥 Test General Hospital')), findsOneWidget);
    expect(inSidebar(find.text('Notifications / Consent')), findsOneWidget);
    expect(inSidebar(find.text('Settings')), findsNothing);
    expect(inSidebar(find.textContaining('Signed in as')), findsNothing);
  });

  testWidgets('a patient of several hospitals switches from the sidebar', (
    tester,
  ) async {
    final services = testServices(
      session: patientSession(
        hospitals: const [
          HospitalContext(id: 7, name: 'Test General', role: 'Patient'),
          HospitalContext(id: 8, name: 'Second Hospital', role: 'Patient'),
        ],
      ),
    );
    await pumpApp(tester, services);
    await openDrawer(tester);

    await tester.tap(inSidebar(find.text('Test General')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second Hospital').last);
    await tester.pumpAndSettle();

    expect(services.session.state.activeHospitalId, 8);
    expect(inSidebar(find.text('Second Hospital')), findsOneWidget);
  });

  testWidgets('wide screens: the patient sidebar is 256 px and stays open', (
    tester,
  ) async {
    await pumpApp(
      tester,
      testServices(session: patientSession()),
      size: desktopSize,
    );

    expect(tester.getSize(find.byType(Sidebar)).width, 256);
    expect(find.byTooltip('Collapse sidebar'), findsNothing);
  });

  for (final (name, session) in [
    ('visitor', SessionState.signedOut),
    ('staff', staffSession()),
    ('patient', patientSession()),
  ]) {
    testWidgets('$name: the drawer fits a phone with 200% text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpApp(tester, testServices(session: session));
      await openDrawer(tester);

      expect(tester.takeException(), isNull);
    });
  }
}
