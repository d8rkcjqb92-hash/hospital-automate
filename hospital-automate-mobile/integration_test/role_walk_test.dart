// On-device walk of every page each role may open, against a real backend.
//
//   flutter test integration_test/role_walk_test.dart -d <device> \
//     --dart-define=API_ORIGIN=http://localhost:8191 \
//     --dart-define=E2E_PASSWORD=<seed_demo password>
//
// The backend must be a throwaway seed_demo server (config.settings.e2e):
// staff sign in as demo.<role> with the password, the patient as
// demo.patient@example.test. Skipped unless E2E_PASSWORD is given.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hms_mobile/core/app_scope.dart';
import 'package:hms_mobile/core/routing/app_router.dart';
import 'package:hms_mobile/features/navigation/app_shell.dart';
import 'package:hms_mobile/features/navigation/nav_config.dart';
import 'package:hms_mobile/features/navigation/sidebar.dart';
import 'package:hms_mobile/main.dart' as app;
import 'package:hms_mobile/shared/widgets/hms_button.dart';
import 'package:hms_mobile/shared/widgets/hms_text_field.dart';
import 'package:integration_test/integration_test.dart';

const _password = String.fromEnvironment('E2E_PASSWORD');

/// (role label, username); the patient signs in by email.
const _staff = [
  ('Admin', 'demo.admin'),
  ('Receptionist', 'demo.desk.main'),
  ('Doctor', 'demo.doctor1'),
  ('Nurse', 'demo.nurse'),
  ('Pharmacist', 'demo.pharmacist'),
  ('Compounder', 'demo.compounder'),
  ('Hospital Manager', 'demo.manager'),
];
const _patientEmail = 'demo.patient@example.test';

const _maxSettle = Duration(seconds: 12);
const _step = Duration(milliseconds: 200);

/// Pumps until no spinner is left (pages load from the network), at most
/// [_maxSettle]; pumpAndSettle would wait forever on a spinner.
Future<void> settle(WidgetTester tester) async {
  final end = DateTime.now().add(_maxSettle);
  await tester.pump(_step);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(_step);
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty &&
        find.byType(LinearProgressIndicator).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump(_step);
  await tester.tap(finder.first);
  await settle(tester);
}

Future<void> fill(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find
        .byWidgetPredicate((w) => w is HmsTextField && w.label == label)
        .first,
    matching: find.byType(EditableText),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump(_step);
}

BuildContext shellContext(WidgetTester tester) =>
    tester.element(find.byType(AppShell));

Future<void> signOut(WidgetTester tester) async {
  final menu = find.byWidgetPredicate(
    (w) => w is Tooltip && (w.message ?? '').startsWith('Profile menu for'),
  );
  if (menu.evaluate().isEmpty) return;
  await tapAndSettle(tester, menu);
  await tapAndSettle(tester, find.text('Logout'));
}

Future<void> staffSignIn(WidgetTester tester, String username) async {
  GoRouter.of(shellContext(tester)).go('/staff-login');
  await settle(tester);
  await fill(tester, 'Username or email', username);
  await fill(tester, 'Password', _password);
  await tapAndSettle(tester, find.text('Continue'));
}

Future<void> patientSignIn(WidgetTester tester) async {
  GoRouter.of(shellContext(tester)).go('/patient-login');
  await settle(tester);
  await tapAndSettle(tester, find.text('Email'));
  await fill(tester, 'Email', _patientEmail);
  await fill(tester, 'Password', _password);
  await tapAndSettle(tester, find.widgetWithText(HmsButton, 'Sign in'));
}

/// Opens the sidebar and checks it lists [label]; then closes it.
Future<void> checkSidebarShows(WidgetTester tester, String label) async {
  await tapAndSettle(tester, find.byTooltip('Open navigation'));
  expect(
    find.descendant(of: find.byType(Sidebar), matching: find.text(label)),
    findsWidgets,
    reason: 'sidebar lists $label',
  );
  await tapAndSettle(tester, find.byTooltip('Close navigation'));
}

/// Visits every sidebar page the signed-in role may open (the router's
/// own permission check) and returns the problems found.
Future<List<String>> walkPermittedPages(WidgetTester tester, String who) async {
  final services = AppScope.read(shellContext(tester));
  final state = services.session.state;
  final groups = state.isPatient ? patientNav : staffNav;
  final problems = <String>[];
  var visited = 0;
  for (final group in groups) {
    for (final item in group.items) {
      if (redirectFor(state, item.path) != null) continue;
      GoRouter.of(shellContext(tester)).go(item.path);
      await settle(tester);
      visited++;
      final error = tester.takeException();
      final router = GoRouter.of(shellContext(tester));
      final at = router.routerDelegate.currentConfiguration.uri.path;
      if (error != null) problems.add('$who ${item.path}: exception $error');
      if (find.textContaining('not in the mobile app').evaluate().isNotEmpty) {
        problems.add('$who ${item.path}: placeholder');
      }
      if (at != item.path) problems.add('$who ${item.path}: moved to $at');
    }
  }
  debugPrint('ROLE-WALK $who: $visited pages, ${problems.length} problems');
  for (final p in problems) {
    debugPrint('ROLE-WALK problem: $p');
  }
  return problems;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'every role opens every page it may, with no placeholder or error',
    (tester) async {
      await app.main();
      await settle(tester);
      final problems = <String>[];

      for (final (role, username) in _staff) {
        await signOut(tester);
        await staffSignIn(tester, username);
        final state = AppScope.read(shellContext(tester)).session.state;
        expect(state.activeRole, role, reason: '$username signs in as $role');
        await checkSidebarShows(tester, 'Home');
        problems.addAll(await walkPermittedPages(tester, role));
      }

      await signOut(tester);
      await patientSignIn(tester);
      expect(
        AppScope.read(shellContext(tester)).session.state.isPatient,
        isTrue,
      );
      problems.addAll(await walkPermittedPages(tester, 'Patient'));
      await signOut(tester);

      expect(problems, isEmpty);
    },
    skip: _password.isEmpty,
    timeout: const Timeout(Duration(minutes: 20)),
  );
}
