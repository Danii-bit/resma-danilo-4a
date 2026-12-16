import 'dart:convert';

import 'storage/key_value_store.dart';

/// Local JSON persistence with recovery.
///
/// The physical storage differs per platform (files on Android, browser storage
/// on the web build) but the behaviour is identical everywhere: a save is
/// validated before it is trusted, writes are promoted atomically, the previous
/// good copy is kept, and a save that cannot be read is quarantined under a new
/// name rather than being deleted.
class SaveService {
  static const _key = 'qtales_save';
  final KeyValueStore _store = createStore();

  String get storageLocation => _store.location;

  Future<String?> readPrimary() => _store.read(_key);
  Future<String?> readBackup() async => _store.read('${_key}_backup');

  Future<void> write(String json) async {
    final current = await _store.readRaw(_key);
    if (current != null) {
      await _store.write('${_key}_backup', current);
    }
    await _store.write(_key, json);
  }

  /// Keeps unreadable data instead of deleting it.
  Future<String?> quarantine(String raw, String reason) async {
    try {
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final name = '${_key}_corrupt_$stamp';
      await _store.write(name, raw);
      return name;
    } catch (_) {
      return null;
    }
  }

  Future<List<String>> quarantinedFiles() async {
    final keys = await _store.listWithPrefix('${_key}_corrupt_');
    return keys.map((k) => '$k (kept for recovery)').toList();
  }

  Future<void> wipe() async {
    await _store.remove(_key);
    await _store.remove('${_key}_backup');
    final keys = await _store.listWithPrefix('${_key}_corrupt_');
    for (final k in keys) {
      await _store.remove(
        k.replaceAll(RegExp(r'\.raw$'), '').replaceAll(RegExp(r'\.bak$'), ''),
      );
    }
  }

  Future<bool> exportText(String fileName, String contents) =>
      _store.exportFile(fileName, contents);

  /// Validates the shape of a save before it is trusted.
  static SaveReadResult parse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const SaveReadResult.invalid('The file is not a Q-Tales save.');
      }
      final version = (decoded['version'] as num?)?.toInt() ?? 1;
      if (version > 3) {
        return SaveReadResult.invalid(
          'This save came from a newer version (v$version).',
        );
      }
      if (version >= 2 && decoded['students'] is! Map) {
        return const SaveReadResult.invalid(
          'The save is missing its learner records.',
        );
      }
      final team = decoded['team'];
      if (team != null && team is! Map<String, dynamic>) {
        return const SaveReadResult.invalid(
          'The save has an unreadable team section.',
        );
      }
      return SaveReadResult.valid(decoded, version);
    } catch (e) {
      return SaveReadResult.invalid('The file is damaged: $e');
    }
  }
}

class SaveReadResult {
  final bool ok;
  final Map<String, dynamic>? data;
  final int? version;
  final String reason;

  const SaveReadResult.valid(Map<String, dynamic> this.data, int this.version)
    : ok = true,
      reason = '';

  const SaveReadResult.invalid(this.reason)
    : ok = false,
      data = null,
      version = null;
}
