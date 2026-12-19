import 'package:material_ui/material_ui.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/localization/locale_controller.dart';
import 'package:hms_mobile/features/dashboard/guest_home.dart';
import 'package:hms_mobile/features/navigation/app_header.dart';
import 'package:hms_mobile/features/navigation/brand_mark.dart';
import 'package:hms_mobile/features/navigation/sidebar.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('phone: the drawer opens from the header and closes again', (
    tester,
  ) async {
    await pumpApp(tester, testServices());
    expect(find.byType(Sidebar), findsNothing);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();

    expect(find.byType(Sidebar), findsOneWidget);
    expect(find.text('FRONT DESK'), findsOneWidget);
    expect(
      find.text('ADMINISTRATION'),
      findsNothing,
      reason: 'visitors never see Administration',
    );

    await tester.tap(find.byTooltip('Close navigation'));
    await tester.pumpAndSettle();

    expect(find.byType(Sidebar), findsNothing);
  });

  testWidgets(
    'phone: choosing a module navigates, closes the drawer and asks a visitor to sign in',
    (tester) async {
      await pumpApp(tester, testServices());
      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(Sidebar),
          matching: find.text('Patients'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Sidebar), findsNothing);
      expect(find.text('Sign-in required'), findsOneWidget);
      expect(
        find.text('Sign in with a staff account that may open Patients.'),
        findsOneWidget,
      );
      // Breadcrumbs: Home › Front desk › Patients
      expect(find.text('Front desk'), findsOneWidget);

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(GuestHome), findsOneWidget);
    },
  );

  testWidgets('the current page is highlighted in the sidebar', (tester) async {
    await pumpApp(tester, testServices(), location: '/queue');
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();

    final queue = tester.getSemantics(find.bySemanticsLabel('Queue').last);
    final home = tester.getSemantics(find.bySemanticsLabel('Home').last);
    expect(queue.flagsCollection.isSelected, Tristate.isTrue);
    expect(home.flagsCollection.isSelected, isNot(Tristate.isTrue));
  });

  testWidgets(
    'tablet: a persistent icon rail, and the menu button opens the full drawer',
    (tester) async {
      await pumpApp(tester, testServices(), size: tabletSize);

      final rail = tester.getSize(find.byType(Sidebar));
      expect(rail.width, 96);

      await tester.tap(find.byTooltip('Open navigation'));
      await tester.pumpAndSettle();
      expect(find.text('FRONT DESK'), findsOneWidget);
    },
  );

  testWidgets(
    'desktop: full sidebar without a menu button, collapsible to the rail',
    (tester) async {
      await pumpApp(tester, testServices(), size: desktopSize);

      expect(find.byTooltip('Open navigation'), findsNothing);
      expect(tester.getSize(find.byType(Sidebar)).width, 216);

      await tester.tap(find.byTooltip('Collapse sidebar'));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(Sidebar)).width, 96);

      // Widening from the rail must not overflow on the way.
      await tester.tap(find.byTooltip('Expand sidebar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(Sidebar)).width, 216);
    },
  );

  for (final (name, size) in [
    ('tablet', tabletSize),
    ('desktop', desktopSize),
  ]) {
    testWidgets('$name: the header spans the top and the sidebar sits below', (
      tester,
    ) async {
      // Regression: the sidebar ran up beside the header and under the iPad
      // status bar, cutting the header short.
      const statusBar = 24.0;
      tester.view.padding = FakeViewPadding(
        top: statusBar * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetPadding);
      await pumpApp(tester, testServices(), size: size);

      final header = tester.getRect(find.byType(AppHeader));
      final sidebar = tester.getRect(find.byType(Sidebar));
      expect(header.topLeft, Offset.zero);
      expect(header.width, size.width);
      expect(sidebar.top, header.bottom);
      expect(sidebar.bottom, size.height);
      // The status bar inset belongs to the header alone.
      expect(
        tester.getTopLeft(find.byType(BrandMark)).dy - sidebar.top,
        lessThan(statusBar),
      );
    });
  }

  testWidgets('signed-in staff see only the modules their role may view', (
    tester,
  ) async {
    final services = testServices(
      session: staffSession(
        role: 'Lab Staff',
        permissions: {'Dashboard.View', 'Laboratory.View'},
      ),
    );
    await pumpApp(tester, services);
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();

    expect(find.text('Laboratory'), findsOneWidget);
    expect(find.text('Patients'), findsNothing);
    expect(find.text('Billing'), findsNothing);
  });

  testWidgets('the language switch stays compact, not header-tall', (
    tester,
  ) async {
    // Regression: seen on the emulator, the toggle filled the 64 px header.
    await pumpApp(tester, testServices());

    expect(tester.getSize(find.text('EN')).height, lessThan(20));
    final option = find
        .ancestor(of: find.text('EN'), matching: find.byType(InkWell))
        .first;
    expect(tester.getSize(option).height, 32);
  });

  testWidgets('the header language switch turns the interface Hindi', (
    tester,
  ) async {
    final services = testServices();
    await pumpApp(tester, services);

    await tester.tap(find.text('हिं'));
    await tester.pumpAndSettle();

    expect(services.locale.language, AppLanguage.hi);
    // A phone draws the photo instead of the title, but still announces it.
    expect(
      find.bySemanticsLabel('आपकी देखभाल, एक ही जगह व्यवस्थित'),
      findsOneWidget,
    );
    // Sign-in buttons removed from the header; no longer check for them here.
  });

  testWidgets('search finds a page and opens it', (tester) async {
    await pumpApp(tester, testServices());

    await tester.tap(find.byTooltip('Jump to a page'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pharm');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pharmacy').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Sign in with a staff account that may open Pharmacy.'),
      findsOneWidget,
    );
  });

  testWidgets('the hospital switcher explains a visitor has no hospitals', (
    tester,
  ) async {
    await pumpApp(tester, testServices());

    await tester.tap(find.bySemanticsLabel('Hospital: Select Hospital'));
    await tester.pumpAndSettle();

    expect(
      find.text('You are not a member of any hospital yet.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'the header has no sign-in buttons for guests (auto-popup handles auth)',
    (tester) async {
      await pumpApp(tester, testServices());

      // Sign-in buttons removed from the header; auto-popup surfaces them.
      expect(find.text('Staff sign in'), findsNothing);
      expect(find.text('Patient sign in'), findsNothing);
    },
  );

  testWidgets('an unknown path falls back to Home', (tester) async {
    await pumpApp(tester, testServices(), location: '/no-such-page');

    expect(find.byType(GuestHome), findsOneWidget);
  });
}
