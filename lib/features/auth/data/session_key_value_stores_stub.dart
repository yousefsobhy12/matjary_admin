import 'remember_me_local_storage.dart';

/// Non-web fallback (the dashboard ships as Flutter Web; this only
/// keeps VM tests and tooling compiling). Both stores are in-memory,
/// so nothing persists across restarts off the web.
class _MemorySessionStore implements SessionKeyValueStore {
  final _values = <String, String>{};

  @override
  String? read(String key) => _values[key];

  @override
  void write(String key, String value) => _values[key] = value;

  @override
  void remove(String key) => _values.remove(key);
}

SessionKeyValueStore createPersistentSessionStore() => _MemorySessionStore();

SessionKeyValueStore createSessionOnlyStore() => _MemorySessionStore();
