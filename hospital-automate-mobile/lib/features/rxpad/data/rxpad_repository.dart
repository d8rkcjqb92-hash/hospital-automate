import 'dart:typed_data';

import '../../../core/network/api_client.dart';
import '../../patient/data/json_read.dart';
import 'rxpad_models.dart';

/// The digital prescription pad's server API (backend/rxpad, `/rxpad/`).
abstract interface class RxpadRepository {
  /// Every handwritten document of a visit the user may see.
  Future<List<HandwrittenRx>> forVisit(int visitId);

  /// Opens the visit's pad (an existing live one is returned as it is).
  Future<HandwrittenRx> open(int visitId);
  Future<HandwrittenRx> get(int id);
  Future<PageContent> page(int id, String pageId);

  /// Compare-and-set: [baseRevision] is the revision the save started from.
  /// Returns the new revision only after the server stored the ink.
  Future<int> savePage(
    int id,
    String pageId,
    int baseRevision,
    Map<String, Object?> document,
  );
  Future<HandwrittenRx> addPage(int id);
  Future<void> removePage(int id, String pageId);
  Future<HandwrittenRx> finalize(int id);
  Future<HandwrittenRx> sign(int id);
  Future<HandwrittenRx> amend(int id);
  Future<HandwrittenRx> voidIt(int id, String reason);
  Future<List<RxEvent>> history(int id);

  /// The PDF, built on the server (authenticated, audited).
  Future<Uint8List> pdf(int id);
}

class ApiRxpadRepository implements RxpadRepository {
  ApiRxpadRepository(this._api);

  final ApiClient _api;

  static const _base = 'rxpad/handwritten-prescriptions';
  static const _saveTimeout = Duration(seconds: 60);

  HandwrittenRx _rx(Object? json) => HandwrittenRx.fromJson(asMap(json));

  @override
  Future<List<HandwrittenRx>> forVisit(int visitId) async {
    final rows = await _api.get(
      '$_base/',
      query: {'visit': visitId},
      decode: (json) => readRows(json),
    );
    final out = <HandwrittenRx>[];
    for (final row in rows) {
      out.add(await get((row['id'] as num).toInt()));
    }
    return out;
  }

  @override
  Future<HandwrittenRx> open(int visitId) =>
      _api.post('$_base/', body: {'visit': visitId}, decode: _rx);

  @override
  Future<HandwrittenRx> get(int id) => _api.get('$_base/$id/', decode: _rx);

  @override
  Future<PageContent> page(int id, String pageId) => _api.get(
    '$_base/$id/pages/$pageId/',
    decode: (json) {
      final map = asMap(json);
      return PageContent(
        revision: (map['revision'] as num).toInt(),
        document: asMap(map['document']),
      );
    },
  );

  @override
  Future<int> savePage(
    int id,
    String pageId,
    int baseRevision,
    Map<String, Object?> document,
  ) => _api.put(
    '$_base/$id/pages/$pageId/',
    body: {'base_revision': baseRevision, 'document': document},
    receiveTimeout: _saveTimeout,
    decode: (json) => (asMap(json)['revision'] as num).toInt(),
  );

  @override
  Future<HandwrittenRx> addPage(int id) =>
      _api.post('$_base/$id/pages/', body: const {}, decode: _rx);

  @override
  Future<void> removePage(int id, String pageId) =>
      _api.delete('$_base/$id/pages/$pageId/');

  @override
  Future<HandwrittenRx> finalize(int id) =>
      _api.post('$_base/$id/finalize/', body: const {}, decode: _rx);

  @override
  Future<HandwrittenRx> sign(int id) =>
      _api.post('$_base/$id/sign/', body: const {}, decode: _rx);

  @override
  Future<HandwrittenRx> amend(int id) =>
      _api.post('$_base/$id/amend/', body: const {}, decode: _rx);

  @override
  Future<HandwrittenRx> voidIt(int id, String reason) =>
      _api.post('$_base/$id/void/', body: {'reason': reason}, decode: _rx);

  @override
  Future<List<RxEvent>> history(int id) => _api.get(
    '$_base/$id/history/',
    decode: (json) => [for (final r in readRows(json)) RxEvent.fromJson(r)],
  );

  @override
  Future<Uint8List> pdf(int id) async =>
      (await _api.getBytes('$_base/$id/pdf/')).bytes;
}
