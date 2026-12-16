import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/backend_health.dart';
import 'package:hms_mobile/features/dashboard/guest_home.dart';

import 'support/test_app.dart';

void main() {
  testWidgets(
    'a phone shows the buttons left of the doctor, without the text',
    (tester) async {
      await pumpApp(tester, testServices(), size: phoneSize);

      expect(find.text('HOSPITAL SERVICES'), findsNothing);
      expect(find.text('Your care, organised in one place'), findsNothing);
      final photo = find.descendant(
        of: find.byType(GuestHome),
        matching: find.byType(Image),
      );
      // Only "Book appointment" remains; sign-in buttons moved to auto-popup.
      expect(
        tester.getRect(find.text('Book appointment')).right,
        lessThan(tester.getRect(photo).left),
      );
    },
  );

  testWidgets('a tablet keeps the welcome text beside the photo', (
    tester,
  ) async {
    await pumpApp(tester, testServices(), size: tabletSize);

    expect(find.text('Your care, organised in one place'), findsOneWidget);
  });

  testWidgets('starts on the guest home with the header and no figures', (
    tester,
  ) async {
    await pumpApp(tester, testServices());

    expect(find.byType(GuestHome), findsOneWidget);
    // Sign-in buttons removed from header/hero; popup handles auth.
    expect(find.text('Staff sign in'), findsNothing);
    expect(find.text('Sign in to see'), findsNWidgets(4));
    expect(find.text('—'), findsNWidgets(4));
  });

  testWidgets('Settings shows the backend address and a healthy result', (
    tester,
  ) async {
    await pumpApp(tester, testServices(), location: '/settings');

    expect(find.text('http://10.0.2.2:8000'), findsOneWidget);
    expect(find.text('hms-backend is healthy'), findsOneWidget);
  });

  testWidgets(
    'Settings shows why the backend is unreachable and checks again',
    (tester) async {
      var calls = 0;
      final services = testServices(
        checkHealth: () async {
          calls++;
          return const HealthResult(
            reachable: false,
            message: 'Cannot reach the backend.',
          );
        },
      );
      await pumpApp(tester, services, location: '/settings');

      expect(find.text('Cannot reach the backend.'), findsOneWidget);

      await tester.ensureVisible(find.text('Check again'));
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();

      expect(calls, 2);
    },
  );
}
