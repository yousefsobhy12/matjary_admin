import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';

void main() {
  group('navigation rail selected colors', () {
    for (final (name, theme, colors) in [
      ('light', AppTheme.light(), AppColors.light),
      ('dark', AppTheme.dark(), AppColors.dark),
    ]) {
      test('$name: label is indigo on the rail, icon onPrimary in pill', () {
        final rail = theme.navigationRailTheme;

        // The label sits beside the indicator pill on the rail
        // surface, so onPrimary would be invisible there; it takes
        // the indigo primary, which reads on the surface in both
        // themes.
        expect(rail.selectedLabelTextStyle?.color, colors.primary);
        expect(rail.selectedLabelTextStyle?.color, isNot(colors.onPrimary));

        // The icon stays inside the indigo pill.
        expect(rail.indicatorColor, colors.primary);
        expect(rail.selectedIconTheme?.color, colors.onPrimary);

        // Unselected destinations are untouched.
        expect(rail.unselectedLabelTextStyle?.color, colors.textSecondary);
        expect(rail.unselectedIconTheme?.color, colors.textSecondary);
      });
    }
  });
}
