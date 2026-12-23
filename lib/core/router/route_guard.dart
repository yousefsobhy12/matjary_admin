import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';

/// Route paths, in one place so the guard and the router agree.
abstract final class AppRoutes {
  static const loading = '/loading';
  static const setup = '/setup';
  static const login = '/login';
  static const notAuthorized = '/not-authorized';
  static const overview = '/overview';
  static const orders = '/orders';
  static const products = '/products';
  static const offers = '/offers';
  static const shipping = '/shipping';
  static const customers = '/customers';

  static const shellRoutes = [
    overview,
    orders,
    products,
    offers,
    shipping,
    customers,
  ];
}

/// Pure redirect decision for go_router: returns the path to redirect
/// to, or `null` to stay. Kept free of Flutter/router types so every
/// combination is unit-tested.
///
/// Rules:
/// - Unconfigured build: everything goes to the setup screen.
/// - Session still restoring: loader.
/// - Signed out: login only.
/// - Signed-in non-admin: not-authorized only; the shell routes are
///   unreachable, not just hidden.
/// - Admin: shell routes; auth screens bounce to the overview.
/// - Guest demo: shell routes on sample data, like an admin.
String? resolveRedirect({
  required AuthStatus status,
  required bool isConfigured,
  required String location,
}) {
  if (!isConfigured) {
    return location == AppRoutes.setup ? null : AppRoutes.setup;
  }
  switch (status) {
    case AuthStatus.checking:
      return location == AppRoutes.loading ? null : AppRoutes.loading;
    case AuthStatus.unauthenticated:
      return location == AppRoutes.login ? null : AppRoutes.login;
    case AuthStatus.nonAdmin:
      return location == AppRoutes.notAuthorized
          ? null
          : AppRoutes.notAuthorized;
    case AuthStatus.admin:
      return isShellLocation(location) ? null : AppRoutes.overview;
    case AuthStatus.demo:
      return isShellLocation(location) ? null : AppRoutes.overview;
  }
}

/// A shell section or one of its sub-pages (e.g. `/orders/<id>`).
bool isShellLocation(String location) {
  return AppRoutes.shellRoutes.any(
    (route) => location == route || location.startsWith('$route/'),
  );
}

/// Sidebar index for a location, matching sub-pages to their
/// section; -1 outside the shell.
int shellIndexForLocation(String location) {
  for (var i = 0; i < AppRoutes.shellRoutes.length; i++) {
    final route = AppRoutes.shellRoutes[i];
    if (location == route || location.startsWith('$route/')) return i;
  }
  return -1;
}
