import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';

void main() {
  group('resolveRedirect', () {
    test('unconfigured build always lands on setup', () {
      for (final status in AuthStatus.values) {
        expect(
          resolveRedirect(
            status: status,
            isConfigured: false,
            location: AppRoutes.overview,
          ),
          AppRoutes.setup,
        );
        expect(
          resolveRedirect(
            status: status,
            isConfigured: false,
            location: AppRoutes.setup,
          ),
          isNull,
        );
      }
    });

    test('checking shows the loader everywhere', () {
      expect(
        resolveRedirect(
          status: AuthStatus.checking,
          isConfigured: true,
          location: AppRoutes.orders,
        ),
        AppRoutes.loading,
      );
      expect(
        resolveRedirect(
          status: AuthStatus.checking,
          isConfigured: true,
          location: AppRoutes.loading,
        ),
        isNull,
      );
    });

    test('signed out can only reach login', () {
      for (final route in AppRoutes.shellRoutes) {
        expect(
          resolveRedirect(
            status: AuthStatus.unauthenticated,
            isConfigured: true,
            location: route,
          ),
          AppRoutes.login,
        );
      }
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          isConfigured: true,
          location: AppRoutes.login,
        ),
        isNull,
      );
    });

    test('signed-in non-admin can never reach the shell', () {
      for (final route in AppRoutes.shellRoutes) {
        expect(
          resolveRedirect(
            status: AuthStatus.nonAdmin,
            isConfigured: true,
            location: route,
          ),
          AppRoutes.notAuthorized,
        );
      }
      expect(
        resolveRedirect(
          status: AuthStatus.nonAdmin,
          isConfigured: true,
          location: AppRoutes.login,
        ),
        AppRoutes.notAuthorized,
      );
      expect(
        resolveRedirect(
          status: AuthStatus.nonAdmin,
          isConfigured: true,
          location: AppRoutes.notAuthorized,
        ),
        isNull,
      );
    });

    test('admin reaches every shell route and bounces off auth screens', () {
      for (final route in AppRoutes.shellRoutes) {
        expect(
          resolveRedirect(
            status: AuthStatus.admin,
            isConfigured: true,
            location: route,
          ),
          isNull,
        );
      }
      // Sub-pages of a shell section (order details) stay reachable.
      expect(
        resolveRedirect(
          status: AuthStatus.admin,
          isConfigured: true,
          location: '${AppRoutes.orders}/a1b2c3d4',
        ),
        isNull,
      );
      expect(shellIndexForLocation('${AppRoutes.orders}/a1b2c3d4'), 1);
      for (final route in [
        AppRoutes.login,
        AppRoutes.notAuthorized,
        AppRoutes.loading,
        AppRoutes.setup,
        '/',
      ]) {
        expect(
          resolveRedirect(
            status: AuthStatus.admin,
            isConfigured: true,
            location: route,
          ),
          AppRoutes.overview,
        );
      }
    });
  });
}
