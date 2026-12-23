import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/preferences/domain/app_settings.dart';
import 'package:matjary_admin/core/preferences/domain/settings_repository.dart';
import 'package:matjary_admin/core/preferences/presentation/settings_cubit.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/auth/domain/repositories/auth_repository.dart';
import 'package:matjary_admin/features/auth/domain/usecases/get_current_profile.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_in.dart';
import 'package:matjary_admin/features/auth/domain/usecases/sign_out.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customer_details.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customer_details_page.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customers_page.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_order_details.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/domain/usecases/update_order_status.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/pages/order_details_page.dart';
import 'package:matjary_admin/features/orders/presentation/pages/orders_page.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/overview/presentation/pages/overview_page.dart';
import 'package:matjary_admin/features/shell/presentation/pages/admin_shell_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockCustomersRepository extends Mock implements CustomersRepository {}

class _MockOrdersRepository extends Mock implements OrdersRepository {}

class _MockOverviewRepository extends Mock implements OverviewRepository {}

class _FakeSettingsRepository implements SettingsRepository {
  @override
  Future<AppSettings> load() async => const AppSettings();

  @override
  Future<void> save(AppSettings settings) async {}
}

const _orderId = 'abcd1234-0000-0000-0000-000000000000';

AdminCustomer _customer() => AdminCustomer(
  id: 'c1',
  name: 'سارة أحمد',
  phone: '01001234567',
  registeredAt: DateTime(2026, 12, 17),
  orderCount: 4,
  totalSpend: 107090,
  lastOrderAt: DateTime(2026, 12, 17),
);

AdminOrderSummary _summary() => AdminOrderSummary(
  id: _orderId,
  status: OrderStatus.delivered,
  paymentMethod: OrderPaymentMethod.cashOnDelivery,
  total: 1250,
  placedAt: DateTime(2026, 12, 17, 14, 30),
  itemCount: 2,
  customerName: 'سارة أحمد',
);

/// Mirrors the real app composition: the sidebar shell around nested
/// section routes, Arabic RTL. Guards Yousef's S6 notes -- back from
/// an order must return to wherever it was opened from, and the
/// customer stat cards must not overflow a narrow window.
void main() {
  late _MockAuthRepository authRepository;
  late _MockCustomersRepository customersRepository;
  late _MockOrdersRepository ordersRepository;
  late _MockOverviewRepository overviewRepository;

  setUp(() {
    authRepository = _MockAuthRepository();
    customersRepository = _MockCustomersRepository();
    ordersRepository = _MockOrdersRepository();
    overviewRepository = _MockOverviewRepository();

    when(() => authRepository.sessionEnded)
        .thenAnswer((_) => const Stream.empty());
    when(() => customersRepository.getCustomers())
        .thenAnswer((_) async => Right([_customer()]));
    when(() => customersRepository.getCustomerDetails('c1')).thenAnswer(
      (_) async => Right(
        AdminCustomerDetails(
          customer: _customer(),
          addresses: const [],
          orders: [_summary()],
        ),
      ),
    );
    when(() => ordersRepository.getOrders())
        .thenAnswer((_) async => Right([_summary()]));
    when(() => ordersRepository.getOrderDetails(_orderId)).thenAnswer(
      (_) async => Right(
        AdminOrderDetails(
          id: _orderId,
          status: OrderStatus.delivered,
          paymentMethod: OrderPaymentMethod.cashOnDelivery,
          subtotal: 1200,
          discountAmount: 0,
          shippingFee: 50,
          total: 1250,
          placedAt: DateTime(2026, 12, 17, 14, 30),
          address: const ShippingAddressSnapshot(
            recipientName: 'سارة أحمد',
            phone: '01001234567',
            governorateAr: 'القاهرة',
            governorateEn: 'Cairo',
            city: 'مدينة نصر',
            street: 'شارع مصطفى النحاس',
          ),
          items: const [],
          customerName: 'سارة أحمد',
        ),
      ),
    );
    when(() => overviewRepository.getOverview()).thenAnswer(
      (_) async => Right(
        OverviewStats(
          salesToday: 107090,
          salesThisMonth: 250000,
          ordersToday: 4,
          ordersByStatus: {for (final status in OrderStatus.values) status: 0},
          dailySales: [
            for (var i = 0; i < OverviewStats.chartDays; i++)
              DailySales(
                day: DateTime(2026, 12, 4 + i),
                total: 0,
                ordersCount: 0,
              ),
          ],
          latestOrders: [
            LatestOrder(
              id: _orderId,
              status: OrderStatus.delivered,
              total: 1250,
              placedAt: DateTime(2026, 12, 17, 14, 30),
              customerName: 'سارة أحمد',
            ),
          ],
          lowStockProducts: const [],
        ),
      ),
    );
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required String initialLocation,
    Size size = const Size(1400, 1000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        ShellRoute(
          builder: (context, state, child) => AdminShellPage(child: child),
          routes: [
            GoRoute(
              path: '/overview',
              builder: (context, state) => BlocProvider<OverviewCubit>(
                create: (_) =>
                    OverviewCubit(getOverview: GetOverview(overviewRepository))
                      ..load(),
                child: const OverviewPage(),
              ),
            ),
            GoRoute(
              path: '/orders',
              builder: (context, state) => BlocProvider<OrdersCubit>(
                create: (_) =>
                    OrdersCubit(getOrders: GetOrders(ordersRepository))..load(),
                child: const OrdersPage(),
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => BlocProvider<OrderDetailsCubit>(
                    create: (_) => OrderDetailsCubit(
                      orderId: state.pathParameters['id']!,
                      getOrderDetails: GetOrderDetails(ordersRepository),
                      updateOrderStatus: UpdateOrderStatus(ordersRepository),
                    )..load(),
                    child: const OrderDetailsPage(),
                  ),
                ),
              ],
            ),
            for (final path in const ['/products', '/offers', '/shipping'])
              GoRoute(
                path: path,
                builder: (context, state) => const SizedBox.shrink(),
              ),
            GoRoute(
              path: '/customers',
              builder: (context, state) => BlocProvider<CustomersCubit>(
                create: (_) => CustomersCubit(
                  getCustomers: GetCustomers(customersRepository),
                )..load(),
                child: const CustomersPage(),
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      BlocProvider<CustomerDetailsCubit>(
                        create: (_) => CustomerDetailsCubit(
                          customerId: state.pathParameters['id']!,
                          getCustomerDetails: GetCustomerDetails(
                            customersRepository,
                          ),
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

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(
            create: (_) => AuthCubit(
              getCurrentProfile: GetCurrentProfile(authRepository),
              signIn: SignIn(authRepository),
              signOut: SignOut(authRepository),
              repository: authRepository,
            ),
          ),
          BlocProvider<SettingsCubit>(
            create: (_) => SettingsCubit(_FakeSettingsRepository()),
          ),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('order opened from a customer returns to that customer', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: '/customers');

    await tapVisible(tester, find.text('سارة أحمد'));
    expect(find.text('عناوين العميل'), findsOneWidget);

    await tapVisible(tester, find.text('#ABCD1234'));
    expect(find.text('عودة'), findsOneWidget);

    await tapVisible(tester, find.text('عودة'));
    expect(find.text('عناوين العميل'), findsOneWidget);
    expect(find.text('طلبات العميل'), findsOneWidget);

    await tapVisible(tester, find.text('العودة إلى العملاء'));
    expect(find.text('إجمالي العملاء'), findsOneWidget);
  });

  testWidgets('order opened from orders returns to the orders list', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: '/orders');

    await tapVisible(tester, find.textContaining('#ABCD1234'));
    expect(find.text('عودة'), findsOneWidget);

    await tapVisible(tester, find.text('عودة'));
    expect(find.textContaining('الكل (1)'), findsOneWidget);
  });

  testWidgets('order opened from overview returns to overview', (tester) async {
    await pumpApp(tester, initialLocation: '/overview');

    await tapVisible(tester, find.text('سارة أحمد'));
    expect(find.text('عودة'), findsOneWidget);

    await tapVisible(tester, find.text('عودة'));
    expect(find.text('أحدث الطلبات'), findsOneWidget);
  });

  testWidgets('deep-linked order falls back to the orders list', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: '/orders/$_orderId');

    expect(find.text('عودة'), findsOneWidget);
    await tapVisible(tester, find.text('عودة'));
    expect(find.textContaining('الكل (1)'), findsOneWidget);
  });

  testWidgets('customer stat cards do not overflow a narrow Arabic window', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: '/customers',
      size: const Size(560, 1100),
    );
    expect(tester.takeException(), isNull);

    await tapVisible(tester, find.text('سارة أحمد'));
    expect(find.text('تاريخ التسجيل'), findsOneWidget);
    expect(find.textContaining('107,090'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('customer stat cards survive larger text scaling', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: '/customers/c1',
      size: const Size(760, 1600),
      textScale: 1.6,
    );
    expect(find.text('تاريخ التسجيل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview stat cards do not overflow a narrow Arabic window', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: '/overview',
      size: const Size(560, 1400),
      textScale: 1.3,
    );
    expect(find.textContaining('107,090'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
