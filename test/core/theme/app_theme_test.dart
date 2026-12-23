import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';

void main() {
  group('navigation rail selected colors', () {
    for (final (name, theme, colors) in [
      ('light', AppTheme.light(), AppColors.light),
      ('dark', AppTheme.dark(), AppColors.dark),
    ]) {
      test('$name: label is indigo on the rail, white icon in pill', () {
        final rail = theme.navigationRailTheme;

        // The label sits beside the indicator pill on the rail
        // surface, so onPrimary would be invisible there; it takes
        // the indigo primary, which reads on the surface in both
        // themes.
        expect(rail.selectedLabelTextStyle?.color, colors.primary);
        expect(rail.selectedLabelTextStyle?.color, isNot(colors.onPrimary));

        // The icon stays inside the solid indigo pill (the deep
        // indigo in both themes, glowing in dark), in white.
        expect(rail.indicatorColor, const Color(0xFF5B4BD6));
        expect(rail.selectedIconTheme?.color, Colors.white);

        // Unselected destinations are untouched.
        expect(rail.unselectedLabelTextStyle?.color, colors.textSecondary);
        expect(rail.unselectedIconTheme?.color, colors.textSecondary);
      });
    }
  });

  group('fonts by locale', () {
    test('Arabic uses IBM Plex Sans Arabic, English Bricolage', () {
      expect(
        AppTheme.light(locale: const Locale('ar'))
            .textTheme
            .bodyMedium
            ?.fontFamily,
        AppTheme.arabicFont,
      );
      expect(
        AppTheme.dark(locale: const Locale('en'))
            .textTheme
            .bodyMedium
            ?.fontFamily,
        AppTheme.englishFont,
      );
      // Each script falls back to the other designed face.
      expect(
        AppTheme.light(locale: const Locale('ar'))
            .textTheme
            .bodyMedium
            ?.fontFamilyFallback,
        contains(AppTheme.englishFont),
      );
    });
  });
}
