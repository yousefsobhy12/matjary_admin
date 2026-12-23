import 'package:supabase_flutter/supabase_flutter.dart';

import 'session_key_value_stores.dart';

/// Minimal synchronous key/value backend for the persisted session.
///
/// On the web the persistent backend is `window.localStorage` (survives
/// closing the browser) and the session-only backend is
/// `window.sessionStorage` (cleared when the tab/browser session ends).
abstract interface class SessionKeyValueStore {
  String? read(String key);
  void write(String key, String value);
  void remove(String key);
}

/// Supabase session storage behind the «تذكّرني» / "Remember me" choice.
///
/// Remember-me ON writes the session to the persistent store, exactly
/// like the SDK default. Remember-me OFF writes it to the session-only
/// store, so closing the browser signs the admin out. The password is
/// never stored anywhere; only the Supabase session token is, in one
/// of the two browser stores.
class RememberMeLocalStorage extends LocalStorage {
  RememberMeLocalStorage({
    required this._persistentStore,
    required this._sessionStore,
    required this.persistSessionKey,
  });

  /// Platform default: localStorage vs sessionStorage on the web.
  factory RememberMeLocalStorage.platform({required String persistSessionKey}) {
    return RememberMeLocalStorage(
      persistentStore: createPersistentSessionStore(),
      sessionStore: createSessionOnlyStore(),
      persistSessionKey: persistSessionKey,
    );
  }

  final SessionKeyValueStore _persistentStore;
  final SessionKeyValueStore _sessionStore;
  final String persistSessionKey;

  /// Defaults to ON, matching the previous always-persistent behavior.
  bool _rememberMe = true;
  bool get rememberMe => _rememberMe;

  /// Called right before sign-in with the checkbox value, so the
  /// session Supabase persists lands in the chosen store. Token
  /// refreshes keep using the same choice until sign-out.
  void setRememberMe(bool value) => _rememberMe = value;

  @override
  Future<void> initialize() async {
    // A session found only in the session store was created with
    // remember-me OFF; keep refreshing it there instead of silently
    // promoting it to persistent storage.
    if (_sessionStore.read(persistSessionKey) != null) {
      _rememberMe = false;
    }
  }

  @override
  Future<bool> hasAccessToken() async =>
      _sessionStore.read(persistSessionKey) != null ||
      _persistentStore.read(persistSessionKey) != null;

  @override
  Future<String?> accessToken() async =>
      _sessionStore.read(persistSessionKey) ??
      _persistentStore.read(persistSessionKey);

  @override
  Future<void> persistSession(String persistSessionString) async {
    if (_rememberMe) {
      _persistentStore.write(persistSessionKey, persistSessionString);
      _sessionStore.remove(persistSessionKey);
    } else {
      _sessionStore.write(persistSessionKey, persistSessionString);
      _persistentStore.remove(persistSessionKey);
    }
  }

  @override
  Future<void> removePersistedSession() async {
    _persistentStore.remove(persistSessionKey);
    _sessionStore.remove(persistSessionKey);
  }
}
