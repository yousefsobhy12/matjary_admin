import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/auth/domain/entities/admin_profile.dart';
import 'package:matjary_admin/features/auth/domain/entities/remembered_login.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';
import 'package:matjary_admin/features/auth/presentation/pages/login_page.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customers_page.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/demo/data/demo_repositories.dart';
import 'package:matjary_admin/features/demo/data/demo_store.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/offers/domain/usecases/get_promo_codes.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/offers/presentation/pages/offers_page.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/pages/orders_page.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/overview/presentation/pages/overview_page.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/products/presentation/pages/products_page.dart';
import 'package:matjary_admin/features/shell/presentation/pages/admin_shell_page.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:matjary_admin/features/shipping/domain/usecases/get_shipping_rates.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:matjary_admin/features/shipping/presentation/pages/shipping_page.dart';

/// A "real" repository that records every call and blows up if the
/// demo ever delegates to it -- the isolation proof.
mixin _Counting {
  int calls = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    throw StateError('real repository called during demo: $invocation');
  }
}

class _CountingOverview with _Counting implements OverviewRepository {}

class _CountingOrders with _Counting implements OrdersRepository {}

class _CountingProducts with _Counting implements ProductsRepository {}

class _CountingOffers with _Counting implements OffersRepository {}

class _CountingShipping with _Counting implements ShippingRepository {}

class _CountingCustomers with _Counting implements CustomersRepository {}

class _FakeAuthRepository implements AuthRepository {
  int signOutCalls = 0;

  @override
  Future<Either<Failure, AdminProfile?>> currentProfile() async =>
      const Right(null);

  @override
  Future<Either<Failure, AdminProfile>> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async => left(const InvalidCredentialsFailure());

  @override
  Future<RememberedLogin> rememberedLogin() async => const RememberedLogin();

  @override
  Future<Either<Failure, Unit>> signOut() async {
    signOutCalls++;
    return const Right(unit);
  }

  @override
  Stream<void> get sessionEnded => const Stream.empty();
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this._settings);
  final AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async {}
}

void main() {
  group('demo isolation', () {
    test('demo calls never reach the real repositories', () async {
      final session = DemoSession(clock: () => DateTime(2026, 12, 23, 12));
      final realOverview = _CountingOverview();
      final realOrders = _CountingOrders();
      final realProducts = _CountingProducts();
      final realOffers = _CountingOffers();
      final realShipping = _CountingShipping();
      final realCustomers = _CountingCustomers();
      final overview = DemoAwareOverviewRepository(
        realOverview,
        session,
      );
      final orders = DemoAwareOrdersRepository(
        realOrders,
        session,
      );
      final products = DemoAwareProductsRepository(
        realProducts,
        session,
      );
      final offers = DemoAwareOffersRepository(
        realOffers,
        session,
      );
      final shipping = DemoAwareShippingRepository(
        realShipping,
        session,
      );
      final customers = DemoAwareCustomersRepository(
        realCustomers,
        session,
      );

      session.enter();
      expect((await overview.getOverview()).isRight(), isTrue);
      expect((await orders.getOrders()).isRight(), isTrue);
      expect(
        (await orders.updateOrderStatus(
          'd3m00001',
          OrderStatus.confirmed,
        )).isRight(),
        isTrue,
      );
      expect(
        (await products.getProductsPage(const ProductsQuery())).isRight(),
        isTrue,
      );
      expect((await offers.getPromoCodes()).isRight(), isTrue);
      expect((await shipping.getShippingRates()).isRight(), isTrue);
      expect((await customers.getCustomers()).isRight(), isTrue);
      final upload = await products.uploadImages(session.store.products.first, [
        PickedProductImage(
          name: 'x.png',
          extension: 'png',
          bytes: Uint8List(0),
        ),
      ]);
      expect(upload.fold((f) => f, (_) => null), isA<DemoImageUploadFailure>());

      for (final real in [
        realOverview,
        realOrders,
        realProducts,
        realOffers,
        realShipping,
        realCustomers,
      ]) {
        expect(real.calls, 0);
      }
    });

    test('guard: demo reaches shell, signed-out does not', () {
      for (final route in AppRoutes.shellRoutes) {
        expect(
          resolveRedirect(
            status: AuthStatus.demo,
            isConfigured: true,
            location: route,
          ),
          isNull,
        );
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
          status: AuthStatus.demo,
          isConfigured: true,
          location: AppRoutes.login,
        ),
        AppRoutes.overview,
      );
    });
  });

  group('demo store mutations', () {
    late DemoSession session;
    setUp(() {
      session = DemoSession(clock: () => DateTime(2026, 12, 23, 12));
      session.enter();
    });

    test('order advance, unpaid-online rule, cancel restores stock', () {
      final store = session.store;
      // Unpaid card order cannot be confirmed, like the real RPC.
      final refused = store.updateOrderStatus(
        'd3m00002',
        OrderStatus.confirmed,
      );
      expect(refused.fold((f) => f, (_) => null), isA<OrderNotPaidFailure>());

      final pendingBefore = store
          .overview(DateTime(2026, 12, 23, 12))
          .pendingOrders;
      expect(
        store
            .updateOrderStatus('d3m00001', OrderStatus.confirmed)
            .getOrElse((_) => OrderStatus.pending),
        OrderStatus.confirmed,
      );
      expect(
        store.overview(DateTime(2026, 12, 23, 12)).pendingOrders,
        pendingBefore - 1,
      );

      // Cancelling the preparing order restores blender stock + promo.
      final blenderBefore = store.products
          .firstWhere((p) => p.id == 'demo-product-blender')
          .stock;
      final welcomeBefore = store.promoCodes
          .firstWhere((p) => p.code == 'WELCOME10')
          .usedCount;
      expect(
        store.updateOrderStatus('d3m00004', OrderStatus.cancelled).isRight(),
        isTrue,
      );
      expect(
        store.products.firstWhere((p) => p.id == 'demo-product-blender').stock,
        blenderBefore + 1,
      );
      expect(
        store.promoCodes.firstWhere((p) => p.code == 'WELCOME10').usedCount,
        welcomeBefore - 1,
      );
    });

    test('product CRUD, variants, delete-with-orders refused', () {
      final store = session.store;
      const draft = ProductDraft(
        categoryId: 'demo-cat-home',
        slug: 'demo-mug',
        nameAr: 'كوب تجريبي',
        nameEn: 'Demo Mug',
        descriptionAr: '',
        descriptionEn: '',
        price: 149,
        stock: 10,
        isFeatured: false,
        isActive: true,
      );
      final created = store
          .createProduct(draft)
          .getOrElse((_) => throw StateError('create failed'));
      expect(store.createProduct(draft).isLeft(), isTrue); // duplicate slug

      final edited = store.updateProduct(
        created.id,
        const ProductDraft(
          categoryId: 'demo-cat-home',
          slug: 'demo-mug',
          nameAr: 'كوب تجريبي',
          nameEn: 'Demo Mug',
          descriptionAr: '',
          descriptionEn: '',
          price: 179,
          stock: 8,
          isFeatured: true,
          isActive: true,
        ),
      );
      expect(edited.getOrElse((_) => created).price, 179);

      final variant = store
          .saveVariant(
            created.id,
            null,
            const VariantDraft(
              sku: 'DEMO-MUG-RED',
              colorAr: 'أحمر',
              colorEn: 'Red',
              priceDelta: 10,
              stock: 5,
              isActive: true,
            ),
          )
          .getOrElse((_) => throw StateError('variant failed'));
      expect(store.deleteVariant(variant.id).isRight(), isTrue);

      expect(store.setProductActive(created.id, false).isRight(), isTrue);
      expect(store.deleteProduct(created.id).isRight(), isTrue);
      // Headphones appear in demo orders: hard delete refused.
      final refused = store.deleteProduct('demo-product-headphones');
      expect(
        refused.fold((f) => f, (_) => null),
        isA<ProductHasOrdersFailure>(),
      );

      // Search + pagination behave like the real list.
      final page = store.productsPage(
        const ProductsQuery(searchText: 'سماعات'),
      );
      expect(page.products.single.slug, 'wireless-headphones');
      expect(store.productsPage(const ProductsQuery()).hasMore, isTrue);
    });

    test('promo add/duplicate/used-delete rule and shipping edit', () {
      final store = session.store;
      const draft = PromoCodeDraft(
        code: 'GUEST20',
        discountType: DiscountType.percent,
        discountValue: 20,
        minOrderAmount: 300,
        isActive: true,
      );
      final created = store
          .createPromoCode(draft)
          .getOrElse((_) => throw StateError('promo failed'));
      expect(store.createPromoCode(draft).isLeft(), isTrue);
      expect(store.setPromoCodeActive(created.id, false).isRight(), isTrue);
      expect(store.deletePromoCode(created.id).isRight(), isTrue);
      final used = store.promoCodes.firstWhere((p) => p.code == 'WELCOME10');
      expect(
        store.deletePromoCode(used.id).fold((f) => f, (_) => null),
        isA<PromoHasOrdersFailure>(),
      );

      final updated = store.updateShippingRate(
        'cairo',
        const ShippingRateDraft(
          fee: 65,
          minDeliveryDays: 1,
          maxDeliveryDays: 2,
          isActive: true,
        ),
      );
      expect(updated.getOrElse((_) => throw StateError('ship')).fee, 65);
      expect(store.sortedShippingRates().length, 27);
    });

    test('customers aggregate from demo orders, cancelled excluded', () {
      final customers = session.store.customers();
      expect(customers.length, 6);
      final mariam = customers.firstWhere((c) => c.id == 'demo-customer-2');
      // One pending + one cancelled: count 2, spend only the pending.
      expect(mariam.orderCount, 2);
      expect(mariam.totalSpend, 749 + 55);
      final details = session.store
          .customerDetails('demo-customer-1')
          .getOrElse((_) => throw StateError('details'));
      expect(details.addresses.length, 2);
      expect(details.orders.length, 2);
    });

    test('exit and re-enter resets every mutation', () {
      session.store.updateOrderStatus('d3m00001', OrderStatus.confirmed);
      session.exit();
      expect(session.isActive, isFalse);
      session.enter();
      final details = session.store
          .orderDetails('d3m00001')
          .getOrElse((_) => throw StateError('order'));
      expect(details.status, OrderStatus.pending);
    });
  });

  group('demo entry widget flow', () {
    Future<({AuthCubit auth, DemoSession session, _FakeAuthRepository repo})>
    pumpApp(
      WidgetTester tester, {
      Locale locale = const Locale('ar'),
      Size size = const Size(1100, 850),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final session = DemoSession(clock: () => DateTime(2026, 12, 23, 12));
      final repo = _FakeAuthRepository();
      final auth = AuthCubit(
        getCurrentProfile: GetCurrentProfile(repo),
        signIn: SignIn(repo),
        signOut: SignOut(repo),
        repository: repo,
        demoSession: session,
      );
      addTearDown(auth.close);
      final settings = SettingsCubit(
        _FakeSettingsRepository(AppSettings(locale: locale)),
      );
      await settings.load();
      addTearDown(settings.close);

      final overview = DemoAwareOverviewRepository(
        _CountingOverview(),
        session,
      );
      final orders = DemoAwareOrdersRepository(
        _CountingOrders(),
        session,
      );
      final products = DemoAwareProductsRepository(
        _CountingProducts(),
        session,
      );
      final offers = DemoAwareOffersRepository(
        _CountingOffers(),
        session,
      );
      final shipping = DemoAwareShippingRepository(
        _CountingShipping(),
        session,
      );
      final customers = DemoAwareCustomersRepository(
        _CountingCustomers(),
        session,
      );

      final refresh = _Refresh(auth);
      addTearDown(refresh.dispose);
      final router = GoRouter(
        initialLocation: AppRoutes.login,
        refreshListenable: refresh,
        redirect: (context, state) => resolveRedirect(
          status: auth.state.status,
          isConfigured: true,
          location: state.uri.path,
        ),
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) => const LoginPage(),
          ),
          ShellRoute(
            builder: (context, state, child) => AdminShellPage(child: child),
            routes: [
              GoRoute(
                path: AppRoutes.overview,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      OverviewCubit(getOverview: GetOverview(overview))..load(),
                  child: const OverviewPage(),
                ),
              ),
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      OrdersCubit(getOrders: GetOrders(orders))..load(),
                  child: const OrdersPage(),
                ),
              ),
              GoRoute(
                path: AppRoutes.products,
                builder: (context, state) => BlocProvider(
                  create: (_) => ProductsCubit(
                    getProducts: GetProducts(products),
                    repository: products,
                  )..load(),
                  child: const ProductsPage(),
                ),
              ),
              GoRoute(
                path: AppRoutes.offers,
                builder: (context, state) => BlocProvider(
                  create: (_) => OffersCubit(
                    getPromoCodes: GetPromoCodes(offers),
                    repository: offers,
                  )..load(),
                  child: const OffersPage(),
                ),
              ),
              GoRoute(
                path: AppRoutes.shipping,
                builder: (context, state) => BlocProvider(
                  create: (_) => ShippingCubit(
                    getShippingRates: GetShippingRates(shipping),
                    repository: shipping,
                  )..load(),
                  child: const ShippingPage(),
                ),
              ),
              GoRoute(
                path: AppRoutes.customers,
                builder: (context, state) => BlocProvider(
                  create: (_) =>
                      CustomersCubit(getCustomers: GetCustomers(customers))
                        ..load(),
                  child: const CustomersPage(),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>.value(value: auth),
            BlocProvider<SettingsCubit>.value(value: settings),
          ],
          child: BlocBuilder<SettingsCubit, AppSettings>(
            builder: (context, state) => MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: state.themeMode,
              locale: state.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              routerConfig: router,
            ),
          ),
        ),
      );
      await auth.checkSession();
      await tester.pumpAndSettle();
      return (auth: auth, session: session, repo: repo);
    }

    testWidgets('guest entry, banner, sections, exit, re-enter resets', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      expect(find.text('تصفح كزائر'), findsOneWidget);

      await tester.tap(find.text('تصفح كزائر'));
      await tester.pumpAndSettle();
      expect(app.auth.state.status, AuthStatus.demo);
      expect(
        find.text('وضع تجريبي — البيانات وهمية ولا تُحفظ'),
        findsOneWidget,
      );
      expect(find.text('أحدث الطلبات'), findsOneWidget);

      // Mutate locally, then browse every section.
      app.session.store.updateOrderStatus('d3m00001', OrderStatus.confirmed);
      for (final icon in [
        Icons.receipt_long_outlined,
        Icons.inventory_2_outlined,
        Icons.local_offer_outlined,
        Icons.local_shipping_outlined,
        Icons.people_outline,
      ]) {
        await tester.tap(find.byIcon(icon).first);
        await tester.pumpAndSettle();
        expect(
          find.text('وضع تجريبي — البيانات وهمية ولا تُحفظ'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }

      await tester.tap(find.text('الخروج من الوضع التجريبي'));
      await tester.pumpAndSettle();
      expect(find.text('تصفح كزائر'), findsOneWidget);
      expect(app.repo.signOutCalls, 0); // demo exit never calls backend

      await tester.tap(find.text('تصفح كزائر'));
      await tester.pumpAndSettle();
      final reset = app.session.store
          .orderDetails('d3m00001')
          .getOrElse((_) => throw StateError('order'));
      expect(reset.status, OrderStatus.pending);
    });

    testWidgets('narrow login with guest button, ar and en, no overflow', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(360, 740));
      await tester.ensureVisible(find.text('تصفح كزائر'));
      await tester.pumpAndSettle();
      expect(find.text('تصفح كزائر'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpApp(
        tester,
        locale: const Locale('en'),
        size: const Size(360, 740),
      );
      await tester.ensureVisible(find.text('Browse as guest'));
      await tester.pumpAndSettle();
      expect(find.text('Browse as guest'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _Refresh extends ChangeNotifier {
  _Refresh(AuthCubit cubit) {
    _sub = cubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
