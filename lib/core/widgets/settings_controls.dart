import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';

/// Language + theme switches, shared by the login screen and the
/// shell so both are reachable before and after sign-in.
class SettingsControls extends StatelessWidget {
  const SettingsControls({super.key, this.compact = false});

  /// Compact renders icon buttons only (shell sidebar footer).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SettingsCubit, AppSettings>(
      builder: (context, settings) {
        final cubit = context.read<SettingsCubit>();
        final isArabic = settings.locale.languageCode == 'ar';
        if (compact) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l10n.language,
                onPressed: () => cubit.setLocale(
                  isArabic ? const Locale('en') : const Locale('ar'),
                ),
                icon: const Icon(Icons.language),
              ),
              IconButton(
                tooltip: l10n.theme,
                onPressed: () => cubit.setDark(!settings.isDark),
                icon: Icon(
                  settings.isDark ? Icons.light_mode : Icons.dark_mode,
                ),
              ),
            ],
          );
        }
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'ar', label: Text(l10n.arabic)),
                ButtonSegment(value: 'en', label: Text(l10n.english)),
              ],
              selected: {settings.locale.languageCode},
              onSelectionChanged: (selection) =>
                  cubit.setLocale(Locale(selection.first)),
            ),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.light_mode),
                  label: Text(l10n.lightMode),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.dark_mode),
                  label: Text(l10n.darkMode),
                ),
              ],
              selected: {settings.isDark},
              onSelectionChanged: (selection) => cubit.setDark(selection.first),
            ),
          ],
        );
      },
    );
  }
}
