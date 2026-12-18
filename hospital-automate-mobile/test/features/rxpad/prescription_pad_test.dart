import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/security/session_controller.dart';
import 'package:hms_mobile/features/doctors/data/directory_repository.dart';
import 'package:hms_mobile/features/rxpad/data/pending_store.dart';

import '../../support/fake_rxpad_repository.dart';
import '../../support/test_app.dart';
import '../doctor/visit_documents_test.dart' show doctorSession, openVisit;

// The Digital Prescription Pad inside the consultation. Synthetic data only.

const _tablet = Size(1024, 1366);

Future<void> open(
  WidgetTester tester,
  FakeRxpadRepository rx, {
  MemoryPendingInkStore? store,
  Size size = _tablet,
  SessionState? session,
}) async {
  await pumpApp(
    tester,
    testServices(
      session: session ?? doctorSession(),
      doctor: FakeDoctorRepository(visitRows: const [openVisit]),
      directory: FakeDirectoryRepository(
        rows: const [DirectoryDoctor(id: 3, name: 'Dr Test Doctor')],
      ),
      rxpad: rx,
      rxpadPending: store,
    ),
    size: size,
    location: '/consultation/5',
  );
}

Future<void> scribble(WidgetTester tester) async {
  final surface = find.byKey(const Key('ink-surface'));
  await tester.ensureVisible(surface);
  await tester.pumpAndSettle();
  final origin = tester.getTopLeft(surface) + const Offset(120, 300);
  final p = TestPointer(7, PointerDeviceKind.stylus);
  await tester.sendEventToBinding(p.down(origin));
  await tester.sendEventToBinding(p.move(origin + const Offset(40, 12)));
  await tester.sendEventToBinding(p.move(origin + const Offset(90, 30)));
  await tester.sendEventToBinding(p.up());
  await tester.pump();
}

String statusText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('save-status'))).data!;

void main() {
  leaveScreenTests();
  testWidgets('the pad is in the visit, above the clinical sections', (
    tester,
  ) async {
    await open(tester, FakeRxpadRepository());
    final pad = find.byKey(const Key('prescription-pad'));
    expect(pad, findsOneWidget);
    expect(find.text('Digital Prescription Pad'), findsOneWidget);
    final padTop = tester.getTopLeft(pad).dy;
    expect(
      padTop,
      lessThan(tester.getTopLeft(find.text('Allergies').first).dy),
    );
  });

  testWidgets(
    'opening creates the document, writing autosaves and says Saved only when stored',
    (tester) async {
      final rx = FakeRxpadRepository();
      await open(tester, rx);
      await tapPad(tester, 'open-pad');
      expect(rx.calls, contains('open'));
      expect(find.byKey(const Key('rx-status')), findsOneWidget);

      await scribble(tester);
      expect(statusText(tester), 'Unsaved changes');
      expect(rx.saves, isEmpty);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(rx.saves, hasLength(1));
      expect(rx.saves.single['strokes'], hasLength(1));
      expect(statusText(tester), 'Saved');
    },
  );

  testWidgets('going offline stores the ink on the device and shows it', (
    tester,
  ) async {
    final rx = FakeRxpadRepository();
    final store = MemoryPendingInkStore();
    await open(tester, rx, store: store);
    await tapPad(tester, 'open-pad');
    rx.offline = true;

    await scribble(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(statusText(tester), startsWith('Offline'));
    expect(store.items, hasLength(1));
    expect(rx.saves, isEmpty);

    rx.offline = false;
    await tapPad(tester, 'retry-save');
    expect(statusText(tester), 'Saved');
    expect(store.items, isEmpty);
  });

  testWidgets('undo and redo reach the page', (tester) async {
    final rx = FakeRxpadRepository();
    await open(tester, rx);
    await tapPad(tester, 'open-pad');
    await scribble(tester);
    await tapPad(tester, 'undo');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(rx.saves.last['strokes'], isEmpty);
    await tapPad(tester, 'redo');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(rx.saves.last['strokes'], hasLength(1));
  });

  testWidgets('pages can be added and deleted after confirmation', (
    tester,
  ) async {
    final rx = FakeRxpadRepository();
    await open(tester, rx);
    await tapPad(tester, 'open-pad');
    await tapPad(tester, 'add-page');
    expect(find.byKey(const Key('page-chip-1')), findsOneWidget);

    await tapPad(tester, 'delete-page');
    expect(rx.calls, isNot(contains('remove')), reason: 'asks first');
    await tester.tap(find.text('Delete page').last);
    await tester.pumpAndSettle();
    expect(rx.calls, contains('remove'));
    expect(find.byKey(const Key('page-chip-1')), findsNothing);
  });

  testWidgets(
    'finalize then sign follow the server lifecycle; finalized pads are read only',
    (tester) async {
      final rx = FakeRxpadRepository();
      await open(tester, rx);
      await tapPad(tester, 'open-pad');
      await tapPad(tester, 'finalize');
      await tester.tap(find.text('Finalize').last);
      await tester.pumpAndSettle();
      expect(rx.calls, contains('finalize'));
      expect(find.text('Read only'), findsOneWidget);
      expect(find.byKey(const Key('undo')), findsNothing);

      await tapPad(tester, 'sign');
      await tester.tap(find.text('Sign').last);
      await tester.pumpAndSettle();
      expect(rx.calls, contains('sign'));
      expect(find.textContaining('Signed'), findsWidgets);
    },
  );

  testWidgets('the PDF comes from the server and goes to the device', (
    tester,
  ) async {
    final rx = FakeRxpadRepository();
    await open(tester, rx);
    await tapPad(tester, 'open-pad');
    await tapPad(tester, 'pdf');
    expect(rx.calls, contains('pdf'));
  });

  testWidgets('a reopened visit shows its pad and recovers unsaved local ink', (
    tester,
  ) async {
    final rx = FakeRxpadRepository();
    final created = await rx.open(5);
    final store = MemoryPendingInkStore();
    await store.put(
      pendingKey(created.id, created.pages.first.pageId),
      PendingInk(
        document: {
          'schema': 1,
          'strokes': [
            {
              'id': 'old',
              'tool': 'pen',
              'color': '#111827',
              'width': 2,
              'opacity': 1,
              'pts': [10, 10, 0.5, 80, 40, 0.5],
            },
          ],
        },
        baseRevision: 0,
      ),
    );
    await open(tester, rx, store: store);
    expect(
      find.text(
        'Recovered handwriting that was not saved before the app closed.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(rx.documents[created.pages.first.pageId]!['strokes'], hasLength(1));
  });

  testWidgets(
    'a reopened visit opens the newest document and lists the others',
    (tester) async {
      final rx = FakeRxpadRepository();
      final original = await rx.open(5);
      await rx.finalize(original.id);
      final amendment = await rx.amend(original.id);
      await open(tester, rx);

      expect(find.byKey(Key('doc-chip-${original.id}')), findsOneWidget);
      expect(find.byKey(Key('doc-chip-${amendment.id}')), findsOneWidget);
      expect(find.textContaining(amendment.reference), findsWidgets);
      expect(
        find.byKey(const Key('finalize')),
        findsOneWidget,
        reason: 'the draft amendment is open',
      );

      await tapPad(tester, 'doc-chip-${original.id}');
      expect(find.text('Read only'), findsOneWidget);
    },
  );

  testWidgets('a document finalized elsewhere says so and can be reloaded', (
    tester,
  ) async {
    final rx = FakeRxpadRepository();
    await open(tester, rx);
    await tapPad(tester, 'open-pad');
    rx.lockedNext = 'locked';
    await scribble(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(statusText(tester), contains('no longer be edited'));
    expect(find.byKey(const Key('reload-pad')), findsOneWidget);
    expect(find.text('Keep mine'), findsNothing);
  });

  testWidgets('a phone layout still shows the pad without overflow', (
    tester,
  ) async {
    await open(tester, FakeRxpadRepository(), size: phoneSize);
    await tapPad(tester, 'open-pad');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('ink-surface')), findsOneWidget);
  });
}

Future<void> tapPad(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void leaveScreenTests() {
  testWidgets(
    'leaving the visit right after writing still saves to the server',
    (tester) async {
      final rx = FakeRxpadRepository();
      await open(tester, rx);
      await tapPad(tester, 'open-pad');
      await scribble(tester);
      expect(rx.saves, isEmpty, reason: 'still inside the debounce');

      // Navigate away: the section is disposed before the debounce fires.
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(rx.saves, hasLength(1));
      expect(rx.saves.single['strokes'], hasLength(1));
    },
  );
}
