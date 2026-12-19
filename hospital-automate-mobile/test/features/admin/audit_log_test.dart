import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/admin/data/admin_models.dart';
import 'package:hms_mobile/features/admin/data/audit_details.dart';

import '../../support/fake_admin_repository.dart';
import '../../support/test_app.dart';

/// AuditLog.jsx and AuditDetails.jsx on the phone. All values synthetic.
void main() {
  group('readAuditDetails (AuditDetails.jsx)', () {
    test('an edit lists each field old -> new, with the reason', () {
      final d = readAuditDetails(
        '{"reason": "Typo", "changes": {"status": {"from": "Waiting", "to": "Done"}}}',
      );
      expect(d!.reason, 'Typo');
      expect(d.changes.single, ('status', 'Waiting', 'Done'));
    });

    test('a removal keeps the values before; other keys are shown as text', () {
      final d = readAuditDetails(
        '{"before": {"name": "Test", "age": null}, "source": "web"}',
      );
      expect(d!.before, [('name', 'Test'), ('age', '—')]);
      expect(d.text, '{"source":"web"}');
    });

    test('plain text and empty details', () {
      expect(readAuditDetails('Signed in')!.text, 'Signed in');
      expect(readAuditDetails(''), isNull);
      expect(readAuditDetails(null), isNull);
    });
  });

  group('Audit log page', () {
    late FakeAdminRepository admin;

    setUp(() {
      admin = FakeAdminRepository()
        ..auditPage = AuditPage(
          count: 120,
          rows: [
            AuditEntry(
              id: 1,
              action: 'encounters.visit.update',
              username: 'demo.doctor1',
              modelName: 'visit',
              objectId: '42',
              ipAddress: '10.0.0.5',
              details: '{"reason": "Late entry", "changes": {"status": {"from": "Waiting", "to": "Completed"}}}',
              createdAt: DateTime.utc(2026, 11, 25, 9, 30),
            ),
            const AuditEntry(id: 2, action: 'auth.staff_login.success'),
          ],
        );
    });

    Future<void> open(WidgetTester tester) => pumpApp(
      tester,
      testServices(session: staffSession(), admin: admin),
      location: '/admin/audit',
    );

    Future<void> tapText(WidgetTester tester, String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Finder field(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(Column))
          .first,
      matching: find.byType(EditableText),
    );

    testWidgets('rows show who, what, which record, details and IP', (
      tester,
    ) async {
      await open(tester);

      expect(admin.auditSearches.single.$2, 1);
      final row = find.byKey(const ValueKey('audit-1'));
      await tester.ensureVisible(row);
      expect(
        find.descendant(
          of: row,
          matching: find.text('encounters.visit.update'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('visit #42')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('demo.doctor1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('10.0.0.5')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.textContaining('Waiting → Completed'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('Late entry')),
        findsOneWidget,
      );
      // A row with no user is the system's.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('audit-2')),
          matching: find.textContaining('system'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('filters are sent when applied and cleared', (tester) async {
      await open(tester);

      await tester.enterText(field('Action').first, 'delete');
      await tester.enterText(field('Record type').first, 'Patient');
      await tester.enterText(field('User').first, 'demo.desk');
      await tapText(tester, 'Apply filters');

      final (filter, page) = admin.auditSearches.last;
      expect(filter.action, 'delete');
      expect(filter.model, 'Patient');
      expect(filter.user, 'demo.desk');
      expect(page, 1);

      await tapText(tester, 'Clear');
      expect(admin.auditSearches.last.$1.isEmpty, isTrue);
    });

    testWidgets('Removed records lists only entered-in-error rows', (
      tester,
    ) async {
      await open(tester);

      await tapText(tester, 'Removed records');

      expect(admin.auditSearches.last.$1.action, 'entered_in_error');
    });

    testWidgets('pages of 50 with next and previous', (tester) async {
      await open(tester);

      expect(find.text('Page 1 of 3 · 120 records'), findsOneWidget);
      await tapText(tester, 'Next');
      expect(admin.auditSearches.last.$2, 2);
      await tapText(tester, 'Previous');
      expect(admin.auditSearches.last.$2, 1);
    });

    testWidgets('a role without the audit trail is told so', (tester) async {
      admin.auditSearchError = const ApiException(
        kind: ApiErrorKind.forbidden,
        statusCode: 403,
      );
      await open(tester);

      expect(
        find.text(
          "Only this hospital's administrators can read the audit trail.",
        ),
        findsOneWidget,
      );
      expect(find.text('Audit trail not available'), findsOneWidget);
    });
  });
}
