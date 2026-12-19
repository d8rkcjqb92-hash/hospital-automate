import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// SecuritySettings.jsx on the phone: the hospital overview for its Admin,
/// the server configuration for platform staff. All values synthetic.
void main() {
  late FakeAdminRepository admin;

  const forbidden = ApiException(kind: ApiErrorKind.forbidden, statusCode: 403);

  final overview = SecurityOverview.fromJson({
    'alerts': [
      {
        'kind': 'failed_logins',
        'user_id': 3,
        'name': 'Test Desk',
        'detail': 'Repeated failed sign-ins',
        'at': '2026-11-25T08:00:00Z',
      },
    ],
    'sessions': [
      {
        'user_id': 4,
        'name': 'Test Doctor',
        'platform': 'android',
        'app_version': '1.0.0',
        'created_at': '2026-11-25T07:00:00Z',
        'last_used_at': '2026-11-25T09:00:00Z',
      },
    ],
    'sign_in_history': [
      {
        'user_id': 4,
        'name': 'Test Doctor',
        'action': 'auth.staff_login.success',
        'at': '2026-11-25T07:00:00Z',
      },
    ],
    'staff': [
      {
        'user_id': 4,
        'name': 'Test Doctor',
        'role': 'Doctor',
        'is_active': true,
        'permissions': ['Patients.View', 'Queue.View'],
      },
    ],
    'settings': {'require_verified_doctors': false, 'unverified_doctors': 2},
  });

  setUp(() => admin = FakeAdminRepository()..overview = overview);

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    testServices(session: staffSession(), admin: admin),
    location: '/admin/security',
  );

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the overview: alerts, sessions, sign-ins and permissions', (
    tester,
  ) async {
    admin.serverError = forbidden;
    await open(tester);

    expect(find.text('1 security alert(s)'), findsOneWidget);
    expect(
      find.text(
        '2 doctor(s) not yet verified; verification is not required yet.',
      ),
      findsOneWidget,
    );
    expect(find.text('Repeated failed sign-ins'), findsOneWidget);
    await scrollTo(tester, find.text('android 1.0.0'));
    expect(find.text('android 1.0.0'), findsOneWidget);
    await scrollTo(tester, find.text('auth.staff_login.success'));
    await scrollTo(tester, find.text('Patients.View, Queue.View'));
    expect(find.text('Patients.View, Queue.View'), findsOneWidget);
    // Platform settings are hidden for a hospital Admin.
    expect(find.text('Server configuration (platform staff)'), findsNothing);
  });

  testWidgets('no alerts and verified doctors read as such', (tester) async {
    admin
      ..serverError = forbidden
      ..overview = SecurityOverview.fromJson({
        'alerts': [],
        'sessions': [],
        'sign_in_history': [],
        'staff': [],
        'settings': {'require_verified_doctors': true, 'unverified_doctors': 0},
      });
    await open(tester);

    expect(find.text('No security alerts'), findsOneWidget);
    expect(
      find.text('Doctors sign only after their registration is verified.'),
      findsOneWidget,
    );
    expect(find.text('Nothing needs attention.'), findsOneWidget);
  });

  testWidgets('platform staff see the server configuration', (tester) async {
    admin
      ..overviewError = forbidden
      ..server = ServerSecurity.fromJson({
        'how_to_change': 'Set them in the server environment.',
        'settings': [
          {
            'key': 'DEBUG',
            'label': 'Debug mode',
            'value': true,
            'secure': false,
            'note': 'Shows error details',
          },
          {'key': 'SESSION_HOURS', 'label': 'Session length', 'value': 8},
        ],
      });
    await open(tester);

    expect(find.text('Server configuration (platform staff)'), findsOneWidget);
    expect(
      find.textContaining('1 setting(s) are not suitable for production'),
      findsOneWidget,
    );
    expect(find.text('Not for production'), findsOneWidget);
    expect(find.text('Information'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.text('DEBUG'), findsOneWidget);
  });

  testWidgets('neither part allowed: a plain explanation', (tester) async {
    admin
      ..overviewError = forbidden
      ..serverError = forbidden;
    await open(tester);

    expect(
      find.text("Only this hospital's Admin can see its security overview."),
      findsOneWidget,
    );
    expect(find.text('Security settings not available'), findsOneWidget);
  });
}
