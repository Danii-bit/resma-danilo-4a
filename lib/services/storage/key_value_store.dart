import 'key_value_store_io.dart'
    if (dart.library.js_interop) 'key_value_store_web.dart'
    as impl;

/// Smallest storage surface the app needs.
///
/// Android writes real files (atomic temp-file + rolling backup + quarantined
/// copies on disk). The web build keeps the same semantics in browser storage so
/// the save format, the recovery rules and every test stay identical.
abstract class KeyValueStore {
  /// Current value only, never the backup. Used to roll the backup forward.
  Future<String?> readRaw(String key);

  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
  Future<List<String>> listWithPrefix(String prefix);

  /// Writes a readable text file the user can copy out (device only).
  /// Returns false where the platform has no filesystem.
  Future<bool> exportFile(String fileName, String contents);

  /// Where the data physically lives, shown in Settings → Diagnostics.
  String get location;
}

KeyValueStore createStore() => impl.createKeyValueStore();
