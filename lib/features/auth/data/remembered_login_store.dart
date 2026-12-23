import 'package:matjary_admin/features/auth/domain/entities/remembered_login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RememberedLoginStore {
  RememberedLoginStore(this._prefs);

  final SharedPreferences _prefs;

  static const _emailKey = 'auth.rememberedEmail';
  static const _rememberMeKey = 'auth.rememberMe';

  RememberedLogin load() {
    return RememberedLogin(
      email: _prefs.getString(_emailKey),
      rememberMe: _prefs.getBool(_rememberMeKey) ?? true,
    );
  }

  /// After a successful sign-in. With remember-me OFF the email is
  /// forgotten too, so a shared computer keeps nothing behind.
  Future<void> save({required String email, required bool rememberMe}) async {
    await _prefs.setBool(_rememberMeKey, rememberMe);
    if (rememberMe) {
      await _prefs.setString(_emailKey, email);
    } else {
      await _prefs.remove(_emailKey);
    }
  }
}
