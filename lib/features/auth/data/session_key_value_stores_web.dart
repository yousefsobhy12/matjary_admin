import 'package:web/web.dart';

import 'remember_me_local_storage.dart';

class _WebSessionStore implements SessionKeyValueStore {
  _WebSessionStore(this._storage);

  final Storage _storage;

  @override
  String? read(String key) => _storage.getItem(key);

  @override
  void write(String key, String value) => _storage.setItem(key, value);

  @override
  void remove(String key) => _storage.removeItem(key);
}

/// Survives closing the browser: remember-me ON.
SessionKeyValueStore createPersistentSessionStore() =>
    _WebSessionStore(window.localStorage);

/// Cleared when the tab/browser session ends: remember-me OFF.
SessionKeyValueStore createSessionOnlyStore() =>
    _WebSessionStore(window.sessionStorage);
