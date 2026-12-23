import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/core/widgets/settings_controls.dart';

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this._settings);

  final AppSettings _settings;
  AppSettings? saved;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

Future<SettingsCubit> _pump(
  WidgetTester tester, {
  AppSettings initial = const AppSettings(),
  Size size = const Size(900, 600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = SettingsCubit(_FakeSettingsRepository(initial));
  await cubit.load();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(body: Center(child: SettingsControls())),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

bool _semanticsSelected(WidgetTester tester, Key key) {
  final semantics = tester.widgetList<Semantics>(
    find.ancestor(of: find.byKey(key), matching: find.byType(Semantics)),
  );
  return semantics.any((s) => s.properties.selected == true);
}

void main() {
  group('SettingsControls pill', () {
    testWidgets('tapping language and theme toggles settings (ar light)', (
      tester,
    ) async {
      final cubit = await _pump(tester);

      expect(find.text('عربي'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(
        _semanticsSelected(tester, const ValueKey('settings-language-ar')),
        isTrue,
      );
      expect(
        _semanticsSelected(tester, const ValueKey('settings-theme-light')),
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('settings-language-en')));
      await tester.pumpAndSettle();
      expect(cubit.state.locale, const Locale('en'));
      expect(
        _semanticsSelected(tester, const ValueKey('settings-language-en')),
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('settings-theme-dark')));
      await tester.pumpAndSettle();
      expect(cubit.state.isDark, isTrue);
      expect(
        _semanticsSelected(tester, const ValueKey('settings-theme-dark')),
        isTrue,
      );

      // And back again.
      await tester.tap(find.byKey(const ValueKey('settings-language-ar')));
      await tester.tap(find.byKey(const ValueKey('settings-theme-light')));
      await tester.pumpAndSettle();
      expect(cubit.state.locale, const Locale('ar'));
      expect(cubit.state.isDark, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('selected is onPrimary, unselected textSecondary, both modes', (
      tester,
    ) async {
      for (final (initial, colors) in [
        (const AppSettings(), AppColors.light),
        (const AppSettings(locale: Locale('en'), isDark: true), AppColors.dark),
      ]) {
        await _pump(tester, initial: initial);
        final selectedLabel = initial.isDark ? 'EN' : 'عربي';
        final unselectedLabel = initial.isDark ? 'عربي' : 'EN';
        // Nearest AnimatedDefaultTextStyle ancestor is the toggle's
        // own (MaterialApp adds one further up).
        TextStyle labelStyle(String label) => tester
            .widgetList<AnimatedDefaultTextStyle>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(AnimatedDefaultTextStyle),
              ),
            )
            .first
            .style;
        final selectedStyle = labelStyle(selectedLabel);
        final unselectedStyle = labelStyle(unselectedLabel);
        expect(selectedStyle.color, colors.onPrimary);
        expect(unselectedStyle.color, colors.textSecondary);

        final selectedIcon = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(
              ValueKey(
                initial.isDark ? 'settings-theme-dark' : 'settings-theme-light',
              ),
            ),
            matching: find.byType(Icon),
          ),
        );
        expect(selectedIcon.color, colors.onPrimary);
      }
    });

    testWidgets('no overflow at 360px, arabic light and english dark', (
      tester,
    ) async {
      await _pump(tester, size: const Size(360, 640));
      expect(tester.takeException(), isNull);
      final pill = tester.getSize(find.byType(SettingsControls));
      expect(pill.width, lessThanOrEqualTo(360));

      await _pump(
        tester,
        initial: const AppSettings(locale: Locale('en'), isDark: true),
        size: const Size(360, 640),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('touch targets are at least 40px tall', (tester) async {
      await _pump(tester);
      for (final key in const [
        ValueKey('settings-language-ar'),
        ValueKey('settings-language-en'),
        ValueKey('settings-theme-light'),
        ValueKey('settings-theme-dark'),
      ]) {
        expect(
          tester.getSize(find.byKey(key)).height,
          greaterThanOrEqualTo(40),
        );
      }
    });
  });
}
