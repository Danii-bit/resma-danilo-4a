import 'package:shared_preferences/shared_preferences.dart';

import 'key_value_store.dart';

/// Browser-backed store for the web build.
///
/// The save format, the rolling backup and the quarantine list are identical to
/// the device store, so progress behaves the same way in a browser. Browser
/// storage can be cleared by the user, which is a browser rule, not an app bug.
class WebKeyValueStore implements KeyValueStore {
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<String?> readRaw(String key) async =>
      (await _prefs).getString('$key.raw');

  @override
  Future<String?> read(String key) async {
    final p = await _prefs;
    return p.getString('$key.raw') ?? p.getString('$key.bak');
  }

  @override
  Future<void> write(String key, String value) async {
    final p = await _prefs;
    final current = p.getString('$key.raw');
    if (current != null) await p.setString('$key.bak', current);
    await p.setString('$key.raw', value);
  }

  @override
  Future<void> remove(String key) async {
    final p = await _prefs;
    await p.remove('$key.raw');
    await p.remove('$key.bak');
  }

  @override
  Future<List<String>> listWithPrefix(String prefix) async {
    final p = await _prefs;
    return p.getKeys().where((k) => k.startsWith(prefix)).toList();
  }

  @override
  Future<bool> exportFile(String fileName, String contents) async {
    // A browser cannot write into the app folder, so the file is kept in the
    // same browser storage under the requested name. Settings → Diagnostics
    // offers Copy, which is the reliable way to get it off the machine.
    final p = await _prefs;
    await p.setString('export.$fileName', contents);
    return true;
  }

  @override
  String get location => 'browser storage (localStorage)';
}

KeyValueStore createKeyValueStore() => WebKeyValueStore();
