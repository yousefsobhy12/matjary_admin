import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository) : super(const AppSettings());

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(await _repository.load());
  }

  Future<void> setLocale(Locale locale) async {
    final next = state.copyWith(locale: locale);
    emit(next);
    await _repository.save(next);
  }

  Future<void> setDark(bool isDark) async {
    final next = state.copyWith(isDark: isDark);
    emit(next);
    await _repository.save(next);
  }
}
