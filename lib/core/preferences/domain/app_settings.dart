import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// Persisted UI preferences: language (Arabic/English) and theme.
/// Arabic is the default, matching Matjary.
class AppSettings extends Equatable {
  const AppSettings({this.locale = const Locale('ar'), this.isDark = false});

  final Locale locale;
  final bool isDark;

  ThemeMode get themeMode => isDark ? ThemeMode.dark : ThemeMode.light;

  AppSettings copyWith({Locale? locale, bool? isDark}) {
    return AppSettings(
      locale: locale ?? this.locale,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  List<Object?> get props => [locale, isDark];
}
