import 'package:matjary_admin/features/auth/data/models/admin_profile_model.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Talks to Supabase Auth + the `profiles` table. The dashboard never
/// writes profiles: `is_admin` is set manually in the SQL editor, and
/// column-level grants make it unwritable from any client anyway.
class SupabaseAuthDataSource {
  SupabaseAuthDataSource(this._client);

  final SupabaseClient _client;

  Future<AdminProfile?> currentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user);
  }

  Future<AdminProfile> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Sign-in returned no user.');
    }
    return _fetchProfile(user);
  }

  Future<void> signOut() => _client.auth.signOut();

  Stream<void> get sessionEnded => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.signedOut)
      .map((_) {});

  Future<AdminProfile> _fetchProfile(User user) async {
    final row = await _client
        .from('profiles')
        .select('id, full_name, is_admin')
        .eq('id', user.id)
        .maybeSingle();
    if (row == null) {
      // No profile row yet: treat as a plain non-admin account rather
      // than crashing. The guard keeps it out of the shell.
      return AdminProfile(id: user.id, email: user.email ?? '', isAdmin: false);
    }
    return AdminProfileModel.fromMap(row, email: user.email ?? '');
  }
}
