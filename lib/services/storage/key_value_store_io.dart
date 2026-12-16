import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'key_value_store.dart';

/// File-backed store for Android/desktop.
///
/// Keys map to files inside the application documents directory. Writes are
/// temp-file first, then the previous good copy is kept as `<key>.bak`, so a
/// crash mid-write can never destroy a child's progress.
class FileKeyValueStore implements KeyValueStore {
  String? _dir;

  Future<String> _resolve() async {
    if (_dir != null) return _dir!;
    final d = await getApplicationDocumentsDirectory();
    return _dir = d.path;
  }

  Future<File> _file(String key) async => File('${await _resolve()}/$key.json');

  @override
  Future<String?> readRaw(String key) async {
    try {
      final f = await _file(key);
      return await f.exists() ? await f.readAsString() : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> read(String key) async {
    try {
      final f = await _file(key);
      if (await f.exists()) return await f.readAsString();
      final bak = File('${f.path}.bak');
      if (await bak.exists()) return await bak.readAsString();
    } catch (_) {
      // Unreadable is treated as missing; the caller has a recovery path.
    }
    return null;
  }

  @override
  Future<void> write(String key, String value) async {
    final f = await _file(key);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(value, flush: true);
    if (await f.exists()) {
      await f.copy('${f.path}.bak');
      await f.delete();
    }
    await tmp.rename(f.path);
  }

  @override
  Future<void> remove(String key) async {
    final f = await _file(key);
    for (final p in [f.path, '${f.path}.bak', '${f.path}.tmp']) {
      final file = File(p);
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Future<List<String>> listWithPrefix(String prefix) async {
    try {
      final dir = Directory(await _resolve());
      return dir
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((n) => n.startsWith(prefix))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> exportFile(String fileName, String contents) async {
    try {
      final dir = Directory(await _resolve());
      await File('${dir.path}/$fileName').writeAsString(contents, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  String get location => 'app documents folder';
}

KeyValueStore createKeyValueStore() => FileKeyValueStore();
