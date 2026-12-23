import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';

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
        final colors = context.colors;
        final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
        // One slim pill holding both mini toggles, instead of two
        // chunky segmented buttons under the auth form.
        return Center(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.outline.withValues(alpha: 0.35)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDarkTheme ? 0.25 : 0.06,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniToggle(
                  optionWidth: 56,
                  selectedIndex: isArabic ? 0 : 1,
                  options: [
                    _ToggleOption(
                      key: const ValueKey('settings-language-ar'),
                      label: 'عربي',
                      tooltip: '${l10n.language}: ${l10n.arabic}',
                      onTap: () => cubit.setLocale(const Locale('ar')),
                    ),
                    _ToggleOption(
                      key: const ValueKey('settings-language-en'),
                      label: 'EN',
                      tooltip: '${l10n.language}: ${l10n.english}',
                      onTap: () => cubit.setLocale(const Locale('en')),
                    ),
                  ],
                ),
                Container(
                  width: 1,
                  height: 24,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  color: colors.surfaceMuted,
                ),
                _MiniToggle(
                  optionWidth: 44,
                  selectedIndex: settings.isDark ? 1 : 0,
                  options: [
                    _ToggleOption(
                      key: const ValueKey('settings-theme-light'),
                      icon: Icons.light_mode,
                      tooltip: '${l10n.theme}: ${l10n.lightMode}',
                      onTap: () => cubit.setDark(false),
                    ),
                    _ToggleOption(
                      key: const ValueKey('settings-theme-dark'),
                      icon: Icons.dark_mode,
                      tooltip: '${l10n.theme}: ${l10n.darkMode}',
                      onTap: () => cubit.setDark(true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ToggleOption {
  const _ToggleOption({
    required this.key,
    required this.tooltip,
    required this.onTap,
    this.label,
    this.icon,
  });

  final Key key;
  final String tooltip;
  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
}

/// Two-option toggle with a sliding indigo thumb behind the selected
/// option. Directional alignment mirrors the thumb in RTL.
class _MiniToggle extends StatelessWidget {
  const _MiniToggle({
    required this.optionWidth,
    required this.selectedIndex,
    required this.options,
  });

  final double optionWidth;
  final int selectedIndex;
  final List<_ToggleOption> options;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return SizedBox(
      width: optionWidth * options.length,
      height: 40,
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: selectedIndex == 0
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 1 / options.length,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < options.length; i++)
                Expanded(
                  child: _ToggleButton(
                    option: options[i],
                    selected: i == selectedIndex,
                    duration: duration,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.option,
    required this.selected,
    required this.duration,
  });

  final _ToggleOption option;
  final bool selected;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Selected sits on the indigo thumb, so it takes onPrimary;
    // unselected sits on the pill surface and takes textSecondary.
    final foreground = selected ? colors.onPrimary : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: option.tooltip,
      child: Tooltip(
        message: option.tooltip,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: option.key,
            onTap: option.onTap,
            customBorder: const StadiumBorder(),
            focusColor: colors.primary.withValues(alpha: 0.18),
            hoverColor: colors.primary.withValues(alpha: 0.08),
            child: Center(
              child: option.icon != null
                  ? TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: foreground),
                      duration: duration,
                      builder: (context, color, _) =>
                          Icon(option.icon, size: 19, color: color),
                    )
                  : AnimatedDefaultTextStyle(
                      duration: duration,
                      // Inherit the theme font (a bare TextStyle loses
                      // the Arabic-capable family).
                      style:
                          (Theme.of(context).textTheme.labelLarge ??
                                  const TextStyle())
                              .copyWith(
                                color: foreground,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                height: 1,
                              ),
                      child: Text(option.label!),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
