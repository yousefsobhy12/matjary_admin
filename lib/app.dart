import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/core/widgets/glass.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';

class MatjaryAdminApp extends StatelessWidget {
  const MatjaryAdminApp({
    super.key,
    required this.router,
    required this.authCubit,
    required this.settingsCubit,
  });

  final GoRouter router;
  final AuthCubit authCubit;
  final SettingsCubit settingsCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: authCubit),
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
      ],
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          return MaterialApp.router(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(locale: settings.locale),
            darkTheme: AppTheme.dark(locale: settings.locale),
            builder: (context, child) =>
                AuroraBackground(child: child ?? const SizedBox.shrink()),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            routerConfig: router,
          );
        },
      ),
    );
  }
}
