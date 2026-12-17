import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/auth/ui/patient_login_screen.dart';
import 'package:hms_mobile/features/auth/ui/staff_login_screen.dart';
import 'package:hms_mobile/features/dashboard/guest_home.dart';

import '../../support/test_app.dart';

void main() {
  const delay = Duration(milliseconds: 2500);
  final popup = find.text('Create Account');

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(delay);
    await tester.pumpAndSettle();
  }

  for (final (label, screen) in [
    ('Patient sign in', PatientLoginScreen),
    ('Staff sign in', StaffLoginScreen),
  ]) {
    testWidgets('the popup opens after the delay and leads to $label', (
      tester,
    ) async {
      await pumpApp(tester, testServices());
      expect(popup, findsNothing);

      await wait(tester);
      expect(popup, findsOneWidget);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(find.byType(GuestHome), findsNothing);
      expect(find.byType(screen), findsOneWidget);
    });
  }

  testWidgets('the popup does not cover a department message', (tester) async {
    await pumpApp(tester, testServices());
    await tester.scrollUntilVisible(find.text('Wards and beds'), 300);
    await tester.tap(find.text('Wards and beds'));
    await tester.pumpAndSettle();

    await wait(tester);

    expect(find.text('You are not eligible for this work'), findsOneWidget);
    expect(popup, findsNothing);
  });

  testWidgets('the popup does not cover the open menu', (tester) async {
    await pumpApp(tester, testServices());
    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();

    await wait(tester);

    expect(popup, findsNothing);
  });

  testWidgets('the popup opens only once per app run', (tester) async {
    final services = testServices();
    await pumpApp(tester, services);
    await wait(tester);
    expect(popup, findsOneWidget);

    await pumpApp(tester, services);
    await wait(tester);

    expect(popup, findsNothing);
  });

  testWidgets('the popup fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, testServices(), size: const Size(320, 568));

    await wait(tester);

    expect(popup, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
