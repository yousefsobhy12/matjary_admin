import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/entities/remembered_login.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/pages/login_page.dart';
import 'package:matjary_admin/core/preferences/data/shared_preferences_settings_repository.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/features/auth/data/remember_me_local_storage.dart';
import 'package:matjary_admin/features/auth/data/remembered_login_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

class _MemoryStore implements SessionKeyValueStore {
  final values = <String, String>{};

  @override
  String? read(String key) => values[key];

  @override
  void write(String key, String value) => values[key] = value;

  @override
  void remove(String key) => values.remove(key);
}

void main() {
  _loginWidgetTests();
  group('RememberMeLocalStorage', () {
    late _MemoryStore persistent;
    late _MemoryStore sessionOnly;
    late RememberMeLocalStorage storage;

    setUp(() {
      persistent = _MemoryStore();
      sessionOnly = _MemoryStore();
      storage = RememberMeLocalStorage(
        persistentStore: persistent,
        sessionStore: sessionOnly,
        persistSessionKey: 'sb-test-auth-token',
      );
    });

    test('defaults to remember-me ON (persistent store)', () async {
      await storage.initialize();
      await storage.persistSession('token');
      expect(persistent.values['sb-test-auth-token'], 'token');
      expect(sessionOnly.values, isEmpty);
      expect(await storage.hasAccessToken(), isTrue);
      expect(await storage.accessToken(), 'token');
    });

    test('remember-me OFF writes only to the session store', () async {
      persistent.values['sb-test-auth-token'] = 'old';
      storage.setRememberMe(false);
      await storage.persistSession('token');
      expect(sessionOnly.values['sb-test-auth-token'], 'token');
      expect(persistent.values, isEmpty);
    });

    test('switching back ON moves the session to persistent', () async {
      storage.setRememberMe(false);
      await storage.persistSession('token');
      storage.setRememberMe(true);
      await storage.persistSession('token2');
      expect(persistent.values['sb-test-auth-token'], 'token2');
      expect(sessionOnly.values, isEmpty);
    });

    test('restored session-only token stays session-only on refresh', () async {
      sessionOnly.values['sb-test-auth-token'] = 'token';
      await storage.initialize();
      expect(storage.rememberMe, isFalse);
      await storage.persistSession('refreshed');
      expect(sessionOnly.values['sb-test-auth-token'], 'refreshed');
      expect(persistent.values, isEmpty);
    });

    test('removePersistedSession clears both stores', () async {
      persistent.values['sb-test-auth-token'] = 'a';
      sessionOnly.values['sb-test-auth-token'] = 'b';
      await storage.removePersistedSession();
      expect(persistent.values, isEmpty);
      expect(sessionOnly.values, isEmpty);
      expect(await storage.hasAccessToken(), isFalse);
    });
  });

  group('RememberedLoginStore', () {
    test('defaults to remember-me ON with no email', () async {
      SharedPreferences.setMockInitialValues({});
      final store = RememberedLoginStore(await SharedPreferences.getInstance());
      final loaded = store.load();
      expect(loaded.rememberMe, isTrue);
      expect(loaded.email, isNull);
    });

    test('remember-me ON round-trips the email for prefill', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await RememberedLoginStore(prefs)
          .save(email: 'admin@example.com', rememberMe: true);
      final loaded = RememberedLoginStore(prefs).load();
      expect(loaded.email, 'admin@example.com');
      expect(loaded.rememberMe, isTrue);
    });

    test('remember-me OFF forgets the email', () async {
      SharedPreferences.setMockInitialValues({
        'auth.rememberedEmail': 'admin@example.com',
        'auth.rememberMe': true,
      });
      final prefs = await SharedPreferences.getInstance();
      await RememberedLoginStore(prefs)
          .save(email: 'admin@example.com', rememberMe: false);
      final loaded = RememberedLoginStore(prefs).load();
      expect(loaded.email, isNull);
      expect(loaded.rememberMe, isFalse);
    });
  });

  group('theme + language persistence', () {
    test('settings round-trip through shared preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await SharedPreferencesSettingsRepository(prefs)
          .save(const AppSettings(locale: Locale('en'), isDark: true));
      final loaded = await SharedPreferencesSettingsRepository(prefs).load();
      expect(loaded.locale, const Locale('en'));
      expect(loaded.isDark, isTrue);
    });

    test('first run defaults to Arabic light', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final loaded = await SharedPreferencesSettingsRepository(prefs).load();
      expect(loaded.locale, const Locale('ar'));
      expect(loaded.isDark, isFalse);
    });
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._remembered);

  final RememberedLogin _remembered;
  bool? lastRememberMe;

  @override
  Future<Either<Failure, AdminProfile?>> currentProfile() async =>
      const Right(null);

  @override
  Future<Either<Failure, AdminProfile>> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    lastRememberMe = rememberMe;
    return const Left(InvalidCredentialsFailure());
  }

  @override
  Future<RememberedLogin> rememberedLogin() async => _remembered;

  @override
  Future<Either<Failure, Unit>> signOut() async => const Right(unit);

  @override
  Stream<void> get sessionEnded => const Stream.empty();
}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();

  @override
  Future<void> save(AppSettings settings) async {}
}

void _loginWidgetTests() {
  group('login remember-me', () {
    Future<_FakeAuthRepository> pumpLogin(
      WidgetTester tester,
      RememberedLogin remembered,
    ) async {
      final repository = _FakeAuthRepository(remembered);
      final authCubit = AuthCubit(
        getCurrentProfile: GetCurrentProfile(repository),
        signIn: SignIn(repository),
        signOut: SignOut(repository),
        repository: repository,
      );
      addTearDown(authCubit.close);
      final settingsCubit = SettingsCubit(_FakeSettingsRepository());
      addTearDown(settingsCubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: authCubit),
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const LoginPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('prefills remembered email and checked box', (tester) async {
      await pumpLogin(
        tester,
        const RememberedLogin(email: 'admin@example.com'),
      );
      expect(find.text('admin@example.com'), findsOneWidget);
      expect(find.text('تذكّرني'), findsOneWidget);
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
    });

    testWidgets('saved OFF choice starts unchecked, no email', (tester) async {
      await pumpLogin(tester, const RememberedLogin(rememberMe: false));
      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isFalse);
    });

    testWidgets('toggling the box off is passed to sign-in', (tester) async {
      final repository = await pumpLogin(
        tester,
        const RememberedLogin(email: 'admin@example.com'),
      );
      await tester.tap(find.text('تذكّرني'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'secret');
      await tester.tap(find.text('تسجيل الدخول').last);
      await tester.pumpAndSettle();
      expect(repository.lastRememberMe, isFalse);
    });
  });
}
