import 'dart:typed_data';

import 'package:hms_mobile/core/network/api_exception.dart';
import 'package:hms_mobile/features/rxpad/data/rxpad_models.dart';
import 'package:hms_mobile/features/rxpad/data/rxpad_repository.dart';

/// An in-memory prescription pad server: compare-and-set page revisions,
/// the lifecycle, and switches to simulate a lost connection or a conflict.
/// Synthetic data only.
class FakeRxpadRepository implements RxpadRepository {
  FakeRxpadRepository({this.canWrite = true, this.canVoid = false});

  final bool canWrite;
  final bool canVoid;
  final Map<int, String> status = {};
  final Map<int, List<String>> pageIds = {};
  final Map<String, Map<String, Object?>> documents = {};
  final Map<String, int> revisions = {};
  final List<Map<String, Object?>> saves = [];
  final List<String> calls = [];
  bool offline = false;
  bool conflictNext = false;
  String? lockedNext; // a 409 that is not a revision conflict
  int serverRevisionOnConflict = 9;
  int _nextId = 1;
  int _nextPage = 1;

  static const _empty = {
    'schema': 1,
    'width': 794,
    'height': 1123,
    'strokes': [],
  };

  HandwrittenRx _build(int id) {
    final st = status[id]!;
    final editable = st == RxStatus.draft;
    return HandwrittenRx.fromJson({
      'id': id,
      'status': st,
      'version': 1,
      'is_editable': editable,
      'can': {'write': canWrite, 'void': canVoid, 'amend': canWrite},
      'void_reason': '',
      'paper': {
        'hospital': {
          'name': 'Test General Hospital',
          'lines': ['1 Synthetic Road'],
        },
        'doctor': {
          'name': 'Dr Test Doctor',
          'lines': ['MBBS', 'Reg. 12345'],
        },
        'patient': {
          'name': 'Test Patient Two',
          'uhid': 'U-0002',
          'age': 40,
          'gender': 'Female',
        },
        'visit': {'id': 5, 'date': '2026-12-18T09:30:00+05:30'},
        'vitals': 'BP 120/80',
      },
      'pages': [
        for (var i = 0; i < pageIds[id]!.length; i++)
          {
            'page_id': pageIds[id]![i],
            'page_number': i + 1,
            'revision': revisions[pageIds[id]![i]] ?? 0,
            'stroke_count': 0,
          },
      ],
    });
  }

  void _requireOnline() {
    if (offline) throw const ApiException(kind: ApiErrorKind.network);
  }

  String _newPage(int id) {
    final page = 'page-${_nextPage++}';
    pageIds[id]!.add(page);
    documents[page] = Map.of(_empty);
    revisions[page] = 0;
    return page;
  }

  @override
  Future<List<HandwrittenRx>> forVisit(int visitId) async {
    _requireOnline();
    return [for (final id in status.keys) _build(id)];
  }

  @override
  Future<HandwrittenRx> open(int visitId) async {
    _requireOnline();
    calls.add('open');
    final id = _nextId++;
    status[id] = RxStatus.draft;
    pageIds[id] = [];
    _newPage(id);
    return _build(id);
  }

  @override
  Future<HandwrittenRx> get(int id) async {
    _requireOnline();
    return _build(id);
  }

  @override
  Future<PageContent> page(int id, String pageId) async {
    _requireOnline();
    return PageContent(
      revision: revisions[pageId]!,
      document: documents[pageId]!,
    );
  }

  @override
  Future<int> savePage(
    int id,
    String pageId,
    int baseRevision,
    Map<String, Object?> document,
  ) async {
    _requireOnline();
    if (lockedNext != null) {
      throw ApiException(
        kind: ApiErrorKind.conflict,
        statusCode: 409,
        details: {
          'code': 'conflict',
          'reason': lockedNext,
          'status': 'Finalized',
        },
      );
    }
    if (conflictNext) {
      conflictNext = false;
      throw ApiException(
        kind: ApiErrorKind.conflict,
        statusCode: 409,
        details: {
          'code': 'conflict',
          'reason': 'stale_revision',
          'server_revision': '$serverRevisionOnConflict',
        },
      );
    }
    if (baseRevision != revisions[pageId]) {
      throw ApiException(
        kind: ApiErrorKind.conflict,
        statusCode: 409,
        details: {
          'code': 'conflict',
          'reason': 'stale_revision',
          'server_revision': '${revisions[pageId]}',
        },
      );
    }
    saves.add(document);
    documents[pageId] = document;
    return revisions[pageId] = baseRevision + 1;
  }

  @override
  Future<HandwrittenRx> addPage(int id) async {
    _requireOnline();
    _newPage(id);
    return _build(id);
  }

  @override
  Future<void> removePage(int id, String pageId) async {
    _requireOnline();
    pageIds[id]!.remove(pageId);
    calls.add('remove');
  }

  HandwrittenRx _to(int id, String next, String call) {
    status[id] = next;
    calls.add(call);
    return _build(id);
  }

  @override
  Future<HandwrittenRx> finalize(int id) async =>
      _to(id, RxStatus.finalized, 'finalize');

  @override
  Future<HandwrittenRx> sign(int id) async => _to(id, RxStatus.signed, 'sign');

  @override
  Future<HandwrittenRx> amend(int id) async {
    calls.add('amend');
    final copy = _nextId++;
    status[copy] = RxStatus.draft;
    pageIds[copy] = [];
    _newPage(copy);
    return _build(copy);
  }

  @override
  Future<HandwrittenRx> voidIt(int id, String reason) async =>
      _to(id, RxStatus.voided, 'void:$reason');

  @override
  Future<List<RxEvent>> history(int id) async => const [];

  @override
  Future<Uint8List> pdf(int id) async {
    _requireOnline();
    calls.add('pdf');
    return Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
  }
}
