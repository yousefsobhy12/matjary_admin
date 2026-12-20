import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/config/supabase_config.dart';
import 'package:matjary_admin/core/di/injection.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/pages/login_page.dart';
import 'package:matjary_admin/features/auth/presentation/pages/not_authorized_page.dart';
import 'package:matjary_admin/features/auth/presentation/pages/setup_required_page.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customer_details_page.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customers_page.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/pages/order_details_page.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/offers/presentation/pages/offers_page.dart';
import 'package:matjary_admin/features/orders/presentation/pages/orders_page.dart';
import 'package:matjary_admin/features/overview/presentation/pages/overview_page.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/products/presentation/pages/product_editor_page.dart';
import 'package:matjary_admin/features/products/presentation/pages/products_page.dart';
import 'package:matjary_admin/features/shell/presentation/pages/admin_shell_page.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:matjary_admin/features/shipping/presentation/pages/shipping_page.dart';

/// Bridges the auth cubit's stream to go_router's refresh listenable,
/// so every auth change re-runs the guard.
class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(AuthCubit cubit) {
    _subscription = cubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createAppRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: AppRoutes.loading,
    refreshListenable: _AuthRefreshListenable(authCubit),
    redirect: (context, state) => resolveRedirect(
      status: authCubit.state.status,
      isConfigured: SupabaseConfig.isConfigured,
      location: state.uri.path,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: AppRoutes.setup,
        builder: (context, state) => const SetupRequiredPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.notAuthorized,
        builder: (context, state) => const NotAuthorizedPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShellPage(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.overview,
            builder: (context, state) => BlocProvider<OverviewCubit>(
              create: (_) => getIt<OverviewCubit>()..load(),
              child: const OverviewPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => BlocProvider<OrdersCubit>(
              create: (_) => getIt<OrdersCubit>()..load(),
              child: const OrdersPage(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => BlocProvider<OrderDetailsCubit>(
                  create: (_) => getIt<OrderDetailsCubit>(
                    param1: state.pathParameters['id']!,
                  )..load(),
                  child: const OrderDetailsPage(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.products,
            builder: (context, state) => BlocProvider<ProductsCubit>(
              create: (_) => getIt<ProductsCubit>()..load(),
              child: const ProductsPage(),
            ),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => BlocProvider<ProductEditorCubit>(
                  create: (_) =>
                      getIt<ProductEditorCubit>(param1: null)..load(),
                  child: const ProductEditorPage(),
                ),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (context, state) => BlocProvider<ProductEditorCubit>(
                  create: (_) => getIt<ProductEditorCubit>(
                    param1: state.pathParameters['id']!,
                  )..load(),
                  child: const ProductEditorPage(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.offers,
            builder: (context, state) => BlocProvider<OffersCubit>(
              create: (_) => getIt<OffersCubit>()..load(),
              child: const OffersPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.shipping,
            builder: (context, state) => BlocProvider<ShippingCubit>(
              create: (_) => getIt<ShippingCubit>()..load(),
              child: const ShippingPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.customers,
            builder: (context, state) => BlocProvider<CustomersCubit>(
              create: (_) => getIt<CustomersCubit>()..load(),
              child: const CustomersPage(),
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => BlocProvider<CustomerDetailsCubit>(
                  create: (_) => getIt<CustomerDetailsCubit>(
                    param1: state.pathParameters['id']!,
                  )..load(),
                  child: const CustomerDetailsPage(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
