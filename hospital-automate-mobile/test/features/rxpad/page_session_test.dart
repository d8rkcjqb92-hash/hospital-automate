import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/features/rxpad/data/ink.dart';
import 'package:hms_mobile/features/rxpad/data/page_session.dart';
import 'package:hms_mobile/features/rxpad/data/pending_store.dart';

import '../../support/fake_rxpad_repository.dart';

Stroke stroke(String id) => Stroke.fromPoints(
  id: id,
  tool: InkTool.pen,
  color: 0x111827,
  width: 2,
  opacity: 1,
  points: const [InkPoint(5, 5), InkPoint(60, 40)],
);

Future<(FakeRxpadRepository, MemoryPendingInkStore, PageSession)> setup({
  bool editable = true,
}) async {
  final repo = FakeRxpadRepository();
  final rx = await repo.open(1);
  final store = MemoryPendingInkStore();
  final content = await repo.page(rx.id, rx.pages.first.pageId);
  final session = PageSession(
    repository: repo,
    store: store,
    prescriptionId: rx.id,
    page: rx.pages.first,
    revision: content.revision,
    initial: InkDocument.fromJson(content.document),
    editable: editable,
    debounce: const Duration(milliseconds: 100),
    periodic: const Duration(seconds: 1),
  );
  addTearDown(session.dispose);
  return (repo, store, session);
}

void main() {
  _recovery();
  test('Saved appears only after the server stored the ink', () async {
    final (repo, store, s) = await setup();
    s.apply((h) => h.add(stroke('a')));
    expect(s.state, SaveState.unsaved);
    expect(repo.saves, isEmpty);

    expect(await s.flush(), isTrue);

    expect(s.state, SaveState.saved);
    expect(repo.saves.single['strokes'], hasLength(1));
    expect(s.revision, 1);
    expect(
      store.items,
      isEmpty,
      reason: 'local copy is removed once confirmed',
    );
  });

  test('a debounce saves after the pause, not on every stroke', () async {
    final (repo, _, s) = await setup();
    s.apply((h) => h.add(stroke('a')));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    s.apply((h) => h.add(stroke('b')));
    await Future<void>.delayed(const Duration(milliseconds: 70));
    expect(repo.saves, isEmpty, reason: 'the second stroke restarted the wait');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(repo.saves, hasLength(1));
    expect(repo.saves.single['strokes'], hasLength(2));
    expect(s.state, SaveState.saved);
  });

  test('offline keeps the ink locally and says so; retry saves it', () async {
    final (repo, store, s) = await setup();
    repo.offline = true;
    s.apply((h) => h.add(stroke('a')));

    expect(await s.flush(), isFalse);
    expect(s.state, SaveState.offline);
    expect(store.items.values.single.document['strokes'], hasLength(1));

    repo.offline = false;
    expect(await s.save(), isTrue);
    expect(s.state, SaveState.saved);
    expect(store.items, isEmpty);
  });

  test('ink written while a save is in flight is saved too', () async {
    final (repo, _, s) = await setup();
    s.apply((h) => h.add(stroke('a')));
    final first = s.save();
    s.apply((h) => h.add(stroke('b')));
    await first;
    await s.flush();
    expect(repo.saves.last['strokes'], hasLength(2));
    expect(s.state, SaveState.saved);
  });

  test(
    'a conflict is surfaced; keep-mine saves over the server version',
    () async {
      final (repo, _, s) = await setup();
      repo.conflictNext = true;
      s.apply((h) => h.add(stroke('mine')));

      expect(await s.flush(), isFalse);
      expect(s.state, SaveState.conflict);
      expect(s.conflict?.serverRevision, 9);
      expect(repo.saves, isEmpty, reason: 'nothing was overwritten');

      repo.revisions[s.page.pageId] = 9;
      expect(await s.keepMine(), isTrue);
      expect(repo.documents[s.page.pageId]!['strokes'], hasLength(1));
      expect(s.state, SaveState.saved);
    },
  );

  test('use-saved drops local ink for the server version', () async {
    final (repo, store, s) = await setup();
    repo.conflictNext = true;
    s.apply((h) => h.add(stroke('mine')));
    await s.flush();

    await s.useSaved();

    expect(s.history.strokes, isEmpty);
    expect(s.state, SaveState.saved);
    expect(store.items, isEmpty);
  });

  test('ink left on the device is recovered and then saved', () async {
    final repo = FakeRxpadRepository();
    final rx = await repo.open(1);
    final store = MemoryPendingInkStore();
    await store.put(
      pendingKey(rx.id, rx.pages.first.pageId),
      PendingInk(
        document: InkDocument([stroke('lost')]).toJson(),
        baseRevision: 0,
      ),
    );
    final s = PageSession(
      repository: repo,
      store: store,
      prescriptionId: rx.id,
      page: rx.pages.first,
      revision: 0,
      initial: InkDocument.empty,
      editable: true,
    );
    addTearDown(s.dispose);

    await s.recover();
    expect(s.recovered, isTrue);
    expect(s.history.strokes.single.id, 'lost');

    await s.flush();
    expect(repo.documents[rx.pages.first.pageId]!['strokes'], hasLength(1));
  });

  test('a finalized (read-only) page ignores edits', () async {
    final (repo, _, s) = await setup(editable: false);
    s.apply((h) => h.add(stroke('a')));
    expect(s.history.strokes, isEmpty);
    expect(await s.flush(), isTrue);
    expect(repo.saves, isEmpty);
  });
}

void _recovery() {
  test('stale local ink becomes a conflict, not an overwrite', () async {
    final repo = FakeRxpadRepository();
    final rx = await repo.open(1);
    final page = rx.pages.first;
    repo.revisions[page.pageId] = 4; // saved from another device meanwhile
    final store = MemoryPendingInkStore();
    await store.put(
      pendingKey(rx.id, page.pageId),
      PendingInk(
        document: InkDocument([stroke('old')]).toJson(),
        baseRevision: 3,
      ),
    );
    final s = PageSession(
      repository: repo,
      store: store,
      prescriptionId: rx.id,
      page: page,
      revision: 4,
      initial: InkDocument.empty,
      editable: true,
    );
    addTearDown(s.dispose);

    await s.recover();

    expect(s.state, SaveState.conflict);
    expect(s.history.strokes.single.id, 'old');
    expect(repo.saves, isEmpty, reason: 'nothing was sent over the newer save');
    expect(store.items, isNotEmpty, reason: 'the local copy is kept');
    expect(await s.keepMine(), isTrue);
    expect(repo.documents[page.pageId]!['strokes'], hasLength(1));
  });

  test(
    'a document locked elsewhere is "locked", not a keep-mine conflict',
    () async {
      final (repo, _, s) = await setup();
      repo.lockedNext = 'page_missing';
      s.apply((h) => h.add(stroke('a')));

      expect(await s.flush(), isFalse);

      expect(s.state, SaveState.locked);
      expect(s.conflict, isNull);
    },
  );
}
