import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Temporary local copy of ink the server has not confirmed yet, so a restart,
/// crash or lost connection never loses handwriting.
abstract interface class PendingInkStore {
  Future<void> put(String key, PendingInk value);
  Future<PendingInk?> get(String key);
  Future<void> delete(String key);
}

class PendingInk {
  const PendingInk({required this.document, required this.baseRevision});

  factory PendingInk.fromJson(Map<String, Object?> json) => PendingInk(
    document: (json['document'] as Map).cast<String, Object?>(),
    baseRevision: (json['base_revision'] as num).toInt(),
  );

  final Map<String, Object?> document;
  final int baseRevision;

  Map<String, Object?> toJson() => {
    'document': document,
    'base_revision': baseRevision,
  };
}

String pendingKey(int prescriptionId, String pageId) =>
    '$prescriptionId-$pageId';

/// Files in the app's private documents folder (never shared, backed up with the app).
class FilePendingInkStore implements PendingInkStore {
  FilePendingInkStore([this._root]);

  Directory? _root;

  Future<File> _file(String key) async {
    final base = _root ??= Directory(
      '${(await getApplicationDocumentsDirectory()).path}/rxpad_pending',
    );
    if (!await base.exists()) await base.create(recursive: true);
    // Keys are ids and UUIDs; anything else cannot name a file.
    final safe = key.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return File('${base.path}/$safe.json');
  }

  @override
  Future<void> put(String key, PendingInk value) async {
    final file = await _file(key);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(value.toJson()), flush: true);
    await temp.rename(file.path);
  }

  @override
  Future<PendingInk?> get(String key) async {
    try {
      final file = await _file(key);
      if (!await file.exists()) return null;
      return PendingInk.fromJson(
        (jsonDecode(await file.readAsString()) as Map).cast<String, Object?>(),
      );
    } on Object {
      return null; // an unreadable copy is no copy; the server's version stands
    }
  }

  @override
  Future<void> delete(String key) async {
    final file = await _file(key);
    if (await file.exists()) await file.delete();
  }
}

/// For tests, and where no folder is available.
class MemoryPendingInkStore implements PendingInkStore {
  final Map<String, PendingInk> items = {};

  @override
  Future<void> put(String key, PendingInk value) async => items[key] = value;

  @override
  Future<PendingInk?> get(String key) async => items[key];

  @override
  Future<void> delete(String key) async => items.remove(key);
}
