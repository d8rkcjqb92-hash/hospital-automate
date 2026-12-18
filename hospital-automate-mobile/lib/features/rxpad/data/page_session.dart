// ignore_for_file: prefer_initializing_formals
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import 'ink.dart';
import 'pending_store.dart';
import 'rxpad_models.dart';
import 'rxpad_repository.dart';

/// What the doctor is told about the page's ink. [saved] appears only after
/// the server confirmed the write to its storage; until then the ink is also
/// kept in a local recovery copy.
enum SaveState { saved, unsaved, saving, offline, failed, conflict, locked }

class SaveConflict {
  const SaveConflict(this.serverRevision);
  final int serverRevision;
}

/// One page being written: its ink history and its autosave. Debounced after
/// each change, retried periodically, stored locally first, and compare-and-set
/// against the page revision so two devices never silently overwrite each other.
class PageSession extends ChangeNotifier {
  PageSession({
    required RxpadRepository repository,
    required PendingInkStore store,
    required this.prescriptionId,
    required this.page,
    required int revision,
    required InkDocument initial,
    required this.editable,
    this.debounce = const Duration(milliseconds: 1500),
    this.periodic = const Duration(seconds: 15),
  }) : _repo = repository,
       _store = store,
       _base = revision,
       history = InkHistory(initial.strokes);

  final RxpadRepository _repo;
  final PendingInkStore _store;
  final int prescriptionId;
  final PadPage page;
  final bool editable;
  final Duration debounce;
  final Duration periodic;

  InkHistory history;
  SaveState state = SaveState.saved;
  DateTime? lastSavedAt;
  bool recovered = false;
  SaveConflict? conflict;

  int _base;
  int _version = 0;
  int _savedVersion = 0;
  Future<bool>? _inFlight;
  Timer? _debounceTimer;
  Timer? _periodicTimer;
  bool _disposed = false;

  String get _key => pendingKey(prescriptionId, page.pageId);
  bool get _dirty => _version > _savedVersion;
  int get revision => _base;

  /// Restores ink a restart or crash left unsaved on this device.
  Future<void> recover() async {
    if (!editable) return;
    final pending = await _store.get(_key);
    if (pending == null || _disposed) return;
    final found = InkDocument.fromJson(pending.document);
    if (_sameInk(found.strokes, history.strokes)) {
      await _store.delete(_key);
      return;
    }
    history = InkHistory(found.strokes);
    recovered = true;
    if (pending.baseRevision != _base) {
      // The page was saved from elsewhere since this copy was made: let the
      // doctor choose instead of overwriting that save.
      conflict = SaveConflict(_base);
      _set(SaveState.conflict);
      return;
    }
    _markDirty();
  }

  static bool _sameInk(List<Stroke> a, List<Stroke> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i].id == b[i].id);

  void apply(InkHistory Function(InkHistory) change) {
    if (!editable) return;
    final next = change(history);
    if (identical(next, history)) return;
    history = next;
    _markDirty();
  }

  void _markDirty() {
    _version++;
    _set(SaveState.unsaved);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () async {
      await _writeLocal();
      await save();
    });
    _periodicTimer ??= Timer.periodic(periodic, (_) {
      if (_dirty && _inFlight == null && conflict == null) save();
    });
  }

  Future<void> _writeLocal() => _store.put(
    _key,
    PendingInk(
      document: InkDocument(history.strokes).toJson(),
      baseRevision: _base,
    ),
  );

  /// Writes the latest ink to the server. True only when the server confirmed
  /// everything up to the latest change.
  Future<bool> save() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<bool> _run() async {
    while (_dirty && !_disposed) {
      final attempt = _version;
      final document = InkDocument(history.strokes).toJson();
      _set(SaveState.saving);
      try {
        _base = await _repo.savePage(
          prescriptionId,
          page.pageId,
          _base,
          document,
        );
        _savedVersion = attempt;
        lastSavedAt = DateTime.now();
      } on ApiException catch (error) {
        if (error.kind == ApiErrorKind.conflict &&
            error.details['code'] == 'conflict' &&
            error.details['reason'] != 'stale_revision') {
          // Finalized, voided or removed elsewhere: retrying cannot help.
          _set(SaveState.locked);
        } else if (error.kind == ApiErrorKind.conflict &&
            error.details['code'] == 'conflict') {
          conflict = SaveConflict(
            int.tryParse('${error.details['server_revision']}') ?? _base,
          );
          _set(SaveState.conflict);
        } else {
          _set(switch (error.kind) {
            ApiErrorKind.network ||
            ApiErrorKind.timeout ||
            ApiErrorKind.unavailable => SaveState.offline,
            _ => SaveState.failed,
          });
        }
        return false;
      }
    }
    if (_disposed) return false;
    await _store.delete(_key);
    _set(SaveState.saved);
    return true;
  }

  /// Before leaving the page: local copy first, then the server.
  Future<bool> flush() async {
    _debounceTimer?.cancel();
    if (!_dirty) return true;
    await _writeLocal();
    return save();
  }

  /// After a conflict, keep this device's ink and save it over the server's.
  Future<bool> keepMine() async {
    final c = conflict;
    if (c == null) return true;
    _base = c.serverRevision;
    conflict = null;
    _version++;
    return save();
  }

  /// After a conflict, drop this device's ink and show the saved version.
  Future<void> useSaved() async {
    final content = await _repo.page(prescriptionId, page.pageId);
    history = InkHistory(InkDocument.fromJson(content.document).strokes);
    _base = content.revision;
    _savedVersion = _version;
    conflict = null;
    await _store.delete(_key);
    _set(SaveState.saved);
  }

  void _set(SaveState next) {
    state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    _periodicTimer?.cancel();
    super.dispose();
  }
}
