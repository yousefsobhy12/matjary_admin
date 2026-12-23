import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/widgets/brand_mark.dart';
import 'package:matjary_admin/core/widgets/glass.dart';
import 'package:matjary_admin/core/widgets/settings_controls.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';

/// Sidebar shell for the six dashboard sections. On wide screens the
/// rail is extended with labels; on narrow ones it collapses to icons.
/// In Arabic (RTL) the rail sits on the right automatically.
class AdminShellPage extends StatelessWidget {
  const AdminShellPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final location = GoRouterState.of(context).uri.path;
    final selectedIndex = shellIndexForLocation(location);
    final authState = context.select<AuthCubit, AuthState>(
      (cubit) => cubit.state,
    );
    final profile = authState.profile;
    final isDemo = authState.status == AuthStatus.demo;

    final destinations = <(IconData, String)>[
      (Icons.dashboard_outlined, l10n.overview),
      (Icons.receipt_long_outlined, l10n.orders),
      (Icons.inventory_2_outlined, l10n.products),
      (Icons.local_offer_outlined, l10n.offers),
      (Icons.local_shipping_outlined, l10n.shipping),
      (Icons.people_outline, l10n.customers),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final extended = constraints.maxWidth >= 900;
        return Scaffold(
          body: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 0, 14),
                child: GlassSurface(
                  radius: 28,
                  glow: Theme.of(context).brightness == Brightness.dark,
                  child: NavigationRail(
                    extended: extended,
                    selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
                    onDestinationSelected: (index) =>
                        context.go(AppRoutes.shellRoutes[index]),
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const BrandMark(size: 40),
                          if (extended) ...[
                            const SizedBox(width: 12),
                            Text(
                              l10n.appTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (extended && isDemo) ...[
                                Text(
                                  l10n.browseAsGuest,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              if (extended && profile != null) ...[
                                Text(
                                  profile.fullName ?? l10n.adminAccount,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: colors.textPrimary,
                                      ),
                                ),
                                Text(
                                  profile.email,
                                  textDirection: TextDirection.ltr,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.textSecondary),
                                ),
                                const SizedBox(height: 8),
                              ],
                              const SettingsControls(compact: true),
                              IconButton(
                                tooltip: isDemo ? l10n.exitDemo : l10n.signOut,
                                onPressed: () =>
                                    context.read<AuthCubit>().signOut(),
                                icon: const Icon(Icons.logout),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    destinations: [
                      for (final (icon, label) in destinations)
                        NavigationRailDestination(
                          icon: Icon(icon),
                          label: Text(label),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    if (isDemo) const _DemoBanner(),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Slim demo strip above every section: sample-data warning plus
/// the exit action, narrow-safe (text ellipsizes, exit stays).
class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 0),
      child: GlassSurface(
        radius: 999,
        blur: 12,
        borderColor: colors.accent.withValues(alpha: 0.55),
        padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        child: Row(
          children: [
            Icon(Icons.visibility_outlined, size: 18, color: colors.accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.demoBanner,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (MediaQuery.sizeOf(context).width < 640)
              IconButton(
                tooltip: l10n.exitDemo,
                onPressed: () => context.read<AuthCubit>().signOut(),
                icon: Icon(Icons.logout, size: 20, color: colors.textPrimary),
              )
            else
              TextButton.icon(
                onPressed: () => context.read<AuthCubit>().signOut(),
                icon: Icon(Icons.logout, size: 18, color: colors.textPrimary),
                label: Text(
                  l10n.exitDemo,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
