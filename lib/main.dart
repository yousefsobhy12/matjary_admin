import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/app.dart';
import 'package:matjary_admin/core/config/supabase_config.dart';
import 'package:matjary_admin/core/di/injection.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/router/app_router.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseClient? supabaseClient;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    supabaseClient = Supabase.instance.client;
  }

  await configureDependencies(supabaseClient: supabaseClient);

  final settingsCubit = getIt<SettingsCubit>();
  await settingsCubit.load();

  final authCubit = getIt<AuthCubit>();
  // Fire and forget: the guard shows the loader until this resolves.
  authCubit.checkSession();

  runApp(
    MatjaryAdminApp(
      router: createAppRouter(authCubit),
      authCubit: authCubit,
      settingsCubit: settingsCubit,
    ),
  );
}
