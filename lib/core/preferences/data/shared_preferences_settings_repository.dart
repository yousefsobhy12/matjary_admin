import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _localeKey = 'settings.locale';
  static const _darkKey = 'settings.isDark';

  @override
  Future<AppSettings> load() async {
    final code = _prefs.getString(_localeKey);
    return AppSettings(
      locale: code == 'en' ? const Locale('en') : const Locale('ar'),
      isDark: _prefs.getBool(_darkKey) ?? false,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_localeKey, settings.locale.languageCode);
    await _prefs.setBool(_darkKey, settings.isDark);
  }
}
