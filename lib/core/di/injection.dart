import 'package:get_it/get_it.dart';
import 'package:matjary_admin/core/preferences/data/shared_preferences_settings_repository.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/features/auth/data/datasources/supabase_auth_data_source.dart';
import 'package:matjary_admin/features/auth/data/remember_me_local_storage.dart';
import 'package:matjary_admin/features/auth/data/remembered_login_store.dart';
import 'package:matjary_admin/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/customers/data/datasources/supabase_customers_data_source.dart';
import 'package:matjary_admin/features/demo/data/demo_repositories.dart';
import 'package:matjary_admin/features/demo/data/demo_store.dart';
import 'package:matjary_admin/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customer_details.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/offers/data/datasources/supabase_offers_data_source.dart';
import 'package:matjary_admin/features/offers/data/repositories/offers_repository_impl.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/offers/domain/usecases/get_promo_codes.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/orders/data/datasources/supabase_orders_data_source.dart';
import 'package:matjary_admin/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_order_details.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/domain/usecases/update_order_status.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/overview/data/datasources/supabase_overview_data_source.dart';
import 'package:matjary_admin/features/overview/data/repositories/overview_repository_impl.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/products/data/datasources/supabase_products_data_source.dart';
import 'package:matjary_admin/features/products/data/repositories/products_repository_impl.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_product_details.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/shipping/data/datasources/supabase_shipping_data_source.dart';
import 'package:matjary_admin/features/shipping/data/repositories/shipping_repository_impl.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:matjary_admin/features/shipping/domain/usecases/get_shipping_rates.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GetIt getIt = GetIt.instance;

/// Registers everything. [supabaseClient] is non-null only after a
/// successful `Supabase.initialize` with the `--dart-define` values;
/// without it the auth repository reports a configuration failure and
/// the guard shows the setup screen.
Future<void> configureDependencies({
  required SupabaseClient? supabaseClient,
  RememberMeLocalStorage? sessionStorage,
}) async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SettingsRepository>(
    SharedPreferencesSettingsRepository(prefs),
  );
  getIt.registerSingleton<SettingsCubit>(
    SettingsCubit(getIt<SettingsRepository>()),
  );

  // Guest demo: one in-memory session shared by the auth cubit and
  // every repository wrapper below. While it is active the wrappers
  // answer from sample data and never call Supabase.
  final demoSession = DemoSession();
  getIt.registerSingleton<DemoSession>(demoSession);

  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      supabaseClient == null ? null : SupabaseAuthDataSource(supabaseClient),
      sessionStorage: sessionStorage,
      rememberedLoginStore: RememberedLoginStore(prefs),
    ),
  );
  getIt.registerSingleton<OverviewRepository>(
    DemoAwareOverviewRepository(
      OverviewRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseOverviewDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  // Factory: a fresh cubit (and fresh numbers) on every visit.
  getIt.registerFactory<OverviewCubit>(
    () => OverviewCubit(getOverview: GetOverview(getIt<OverviewRepository>())),
  );

  getIt.registerSingleton<OrdersRepository>(
    DemoAwareOrdersRepository(
      OrdersRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseOrdersDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  getIt.registerFactory<OrdersCubit>(
    () => OrdersCubit(getOrders: GetOrders(getIt<OrdersRepository>())),
  );
  getIt.registerFactoryParam<OrderDetailsCubit, String, void>(
    (orderId, _) => OrderDetailsCubit(
      orderId: orderId,
      getOrderDetails: GetOrderDetails(getIt<OrdersRepository>()),
      updateOrderStatus: UpdateOrderStatus(getIt<OrdersRepository>()),
    ),
  );

  getIt.registerSingleton<ProductsRepository>(
    DemoAwareProductsRepository(
      ProductsRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseProductsDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  getIt.registerFactory<ProductsCubit>(
    () => ProductsCubit(
      getProducts: GetProducts(getIt<ProductsRepository>()),
      repository: getIt<ProductsRepository>(),
    ),
  );
  getIt.registerFactoryParam<ProductEditorCubit, String?, void>(
    (productId, _) => ProductEditorCubit(
      productId: productId,
      getProductDetails: GetProductDetails(getIt<ProductsRepository>()),
      repository: getIt<ProductsRepository>(),
    ),
  );

  getIt.registerSingleton<OffersRepository>(
    DemoAwareOffersRepository(
      OffersRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseOffersDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  getIt.registerFactory<OffersCubit>(
    () => OffersCubit(
      getPromoCodes: GetPromoCodes(getIt<OffersRepository>()),
      repository: getIt<OffersRepository>(),
    ),
  );

  getIt.registerSingleton<ShippingRepository>(
    DemoAwareShippingRepository(
      ShippingRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseShippingDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  getIt.registerFactory<ShippingCubit>(
    () => ShippingCubit(
      getShippingRates: GetShippingRates(getIt<ShippingRepository>()),
      repository: getIt<ShippingRepository>(),
    ),
  );

  getIt.registerSingleton<CustomersRepository>(
    DemoAwareCustomersRepository(
      CustomersRepositoryImpl(
        supabaseClient == null
            ? null
            : SupabaseCustomersDataSource(supabaseClient),
      ),
      demoSession,
    ),
  );
  getIt.registerFactory<CustomersCubit>(
    () => CustomersCubit(
      getCustomers: GetCustomers(getIt<CustomersRepository>()),
    ),
  );
  getIt.registerFactoryParam<CustomerDetailsCubit, String, void>(
    (customerId, _) => CustomerDetailsCubit(
      customerId: customerId,
      getCustomerDetails: GetCustomerDetails(getIt<CustomersRepository>()),
    ),
  );

  getIt.registerSingleton<AuthCubit>(
    AuthCubit(
      getCurrentProfile: GetCurrentProfile(getIt<AuthRepository>()),
      signIn: SignIn(getIt<AuthRepository>()),
      signOut: SignOut(getIt<AuthRepository>()),
      repository: getIt<AuthRepository>(),
      demoSession: demoSession,
    ),
  );
}
