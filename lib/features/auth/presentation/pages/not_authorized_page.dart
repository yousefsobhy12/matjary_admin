import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/widgets/brand_mark.dart';
import 'package:matjary_admin/core/widgets/glass.dart';
import 'package:matjary_admin/core/widgets/settings_controls.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';

/// Shown to a signed-in regular customer account. The shell is never
/// built for them; the only way forward is signing out.
class NotAuthorizedPage extends StatelessWidget {
  const NotAuthorizedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final email = context.select<AuthCubit, String?>(
      (cubit) => cubit.state.profile?.email,
    );

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: GlassSurface(
              radius: 28,
              glow: Theme.of(context).brightness == Brightness.dark,
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BrandMark(size: 64)),
                  const SizedBox(height: 20),
                  Icon(
                    Icons.lock_person_outlined,
                    size: 40,
                    color: colors.error,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.notAuthorizedTitle,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.notAuthorizedBody,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (email != null && email.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => context.read<AuthCubit>().signOut(),
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.signOut),
                  ),
                  const SizedBox(height: 28),
                  const SettingsControls(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
