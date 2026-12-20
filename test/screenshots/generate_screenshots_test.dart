/// Renders the README screenshots from the real dashboard screens
/// with sample data only -- no real customer names, phones or
/// orders ever appear here.
///
/// Skipped in a normal test run. Regenerate with:
///
///     flutter test test/screenshots/generate_screenshots_test.dart \
///       --update-goldens --dart-define=GENERATE_SCREENSHOTS=true
///
/// The images land in `docs/screenshots/` at 1440x900. Arabic text
/// needs an Arabic font on the machine (Noto Sans Arabic under
/// /usr/share/fonts on Linux); without it the shots still render,
/// with fallback glyphs. The shots show the real layout and are
/// not a substitute for looking at the dashboard in a browser.
library;

import 'dart:io';

import 'package:flutter/services.dart';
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
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customers_page.dart';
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
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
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
import 'package:mocktail/mocktail.dart';

const _generate = bool.fromEnvironment('GENERATE_SCREENSHOTS');

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockOverviewRepository extends Mock implements OverviewRepository {}

class _MockOrdersRepository extends Mock implements OrdersRepository {}

class _MockProductsRepository extends Mock implements ProductsRepository {}

class _MockOffersRepository extends Mock implements OffersRepository {}

class _MockCustomersRepository extends Mock implements CustomersRepository {}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this._settings);

  final AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async {}
}

final _now = DateTime(2026, 12, 20, 13);

AdminOrderSummary _order(
  String id,
  OrderStatus status,
  double total,
  String customer, {
  OrderPaymentMethod method = OrderPaymentMethod.cashOnDelivery,
  int items = 2,
  int hoursAgo = 3,
}) {
  return AdminOrderSummary(
    id: id,
    status: status,
    paymentMethod: method,
    total: total,
    placedAt: _now.subtract(Duration(hours: hoursAgo)),
    itemCount: items,
    customerName: customer,
  );
}

final _orders = [
  _order(
    'a1b2c3d4-0000-0000-0000-000000000001',
    OrderStatus.pending,
    1850,
    'سارة أحمد',
    hoursAgo: 1,
  ),
  _order(
    'b2c3d4e5-0000-0000-0000-000000000002',
    OrderStatus.preparing,
    3200,
    'عمر خالد',
    method: OrderPaymentMethod.card,
    items: 3,
    hoursAgo: 4,
  ),
  _order(
    'c3d4e5f6-0000-0000-0000-000000000003',
    OrderStatus.shipped,
    940,
    'مريم سامي',
    hoursAgo: 9,
  ),
  _order(
    'd4e5f6a7-0000-0000-0000-000000000004',
    OrderStatus.delivered,
    2450,
    'كريم وليد',
    method: OrderPaymentMethod.card,
    items: 4,
    hoursAgo: 26,
  ),
  _order(
    'e5f6a7b8-0000-0000-0000-000000000005',
    OrderStatus.confirmed,
    610,
    'هبة محمود',
    hoursAgo: 30,
  ),
];

OverviewStats _stats() {
  return OverviewStats(
    salesToday: 5990,
    salesThisMonth: 68450,
    ordersToday: 3,
    ordersByStatus: const {
      OrderStatus.pending: 1,
      OrderStatus.confirmed: 1,
      OrderStatus.preparing: 1,
      OrderStatus.shipped: 1,
      OrderStatus.delivered: 24,
      OrderStatus.cancelled: 2,
    },
    dailySales: [
      for (var i = 13; i >= 0; i--)
        DailySales(
          day: DateTime(2026, 12, 20 - i),
          total: [
            1200,
            0,
            2400,
            1800,
            3100,
            900,
            4200,
            2600,
            1500,
            3800,
            2100,
            4700,
            3300,
            5990,
          ][13 - i].toDouble(),
          ordersCount: 2,
        ),
    ],
    latestOrders: [
      for (final order in _orders.take(4))
        LatestOrder(
          id: order.id,
          status: order.status,
          total: order.total,
          placedAt: order.placedAt,
          customerName: order.customerName,
        ),
    ],
    lowStockProducts: const [
      LowStockProduct(
        id: 'p1',
        nameAr: 'سماعات لاسلكية',
        nameEn: 'Wireless earbuds',
        stock: 3,
        price: 1450,
      ),
      LowStockProduct(
        id: 'p2',
        nameAr: 'حقيبة ظهر',
        nameEn: 'Backpack',
        stock: 0,
        price: 980,
      ),
    ],
  );
}

AdminProductSummary _product(
  String id,
  String nameAr,
  String nameEn,
  double price,
  int stock, {
  double? compareAt,
  bool featured = false,
  bool active = true,
  int variants = 0,
}) {
  return AdminProductSummary(
    id: id,
    categoryId: 'cat-1',
    slug: id,
    nameAr: nameAr,
    nameEn: nameEn,
    price: price,
    compareAtPrice: compareAt,
    stock: stock,
    isFeatured: featured,
    isActive: active,
    variantCount: variants,
  );
}

final _products = [
  _product(
    'wireless-earbuds',
    'سماعات لاسلكية بعزل ضوضاء',
    'Noise-cancelling wireless earbuds',
    1450,
    3,
    compareAt: 1900,
    featured: true,
    variants: 2,
  ),
  _product(
    'backpack',
    'حقيبة ظهر للسفر',
    'Travel backpack',
    980,
    24,
    variants: 3,
  ),
  _product(
    'smart-watch',
    'ساعة ذكية بشاشة أموليد',
    'Smart watch with AMOLED display',
    3250,
    12,
    compareAt: 3900,
    featured: true,
  ),
  _product(
    'desk-lamp',
    'مصباح مكتب قابل للتعديل',
    'Adjustable desk lamp',
    640,
    40,
  ),
  _product(
    'winter-jacket',
    'سترة شتوية مبطنة',
    'Padded winter jacket',
    1750,
    8,
    variants: 4,
  ),
  _product(
    'water-bottle',
    'زجاجة مياه رياضية',
    'Sports water bottle',
    220,
    0,
    active: false,
  ),
];

final _categories = [
  const AdminCategory(
    id: 'cat-1',
    slug: 'electronics',
    nameAr: 'إلكترونيات',
    nameEn: 'Electronics',
    isActive: true,
    sortOrder: 1,
  ),
  const AdminCategory(
    id: 'cat-2',
    slug: 'fashion',
    nameAr: 'أزياء',
    nameEn: 'Fashion',
    isActive: true,
    sortOrder: 2,
  ),
];

final _promoCodes = [
  AdminPromoCode(
    id: 'pc1',
    code: 'WELCOME10',
    discountType: DiscountType.percent,
    discountValue: 10,
    minOrderAmount: 500,
    maxDiscountAmount: 200,
    usageLimit: 100,
    usedCount: 37,
    isActive: true,
  ),
  AdminPromoCode(
    id: 'pc2',
    code: 'SAVE100',
    discountType: DiscountType.fixed,
    discountValue: 100,
    minOrderAmount: 1000,
    usedCount: 12,
    isActive: true,
  ),
  AdminPromoCode(
    id: 'pc3',
    code: 'WINTER25',
    discountType: DiscountType.percent,
    discountValue: 25,
    minOrderAmount: 1500,
    maxDiscountAmount: 500,
    startsAt: DateTime(2026, 12, 1),
    expiresAt: DateTime(2027, 1, 31),
    usageLimit: 50,
    usedCount: 8,
    isActive: true,
  ),
  AdminPromoCode(
    id: 'pc4',
    code: 'OLDCODE',
    discountType: DiscountType.fixed,
    discountValue: 50,
    minOrderAmount: 300,
    usedCount: 5,
    isActive: false,
  ),
];

AdminCustomer _customer(
  String id,
  String name,
  String phone,
  int orders,
  double spend,
  int registeredDay,
) {
  return AdminCustomer(
    id: id,
    name: name,
    phone: phone,
    registeredAt: DateTime(2026, 11, registeredDay),
    orderCount: orders,
    totalSpend: spend,
    lastOrderAt: DateTime(2026, 12, 18),
  );
}

final _customers = [
  _customer('c1', 'سارة أحمد', '01001234567', 6, 9840, 28),
  _customer('c2', 'عمر خالد', '01119876543', 4, 6210, 24),
  _customer('c3', 'مريم سامي', '01223456789', 3, 4180, 19),
  _customer('c4', 'كريم وليد', '01556789012', 2, 3050, 12),
  _customer('c5', 'هبة محمود', '01098765432', 1, 610, 5),
];

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final existing = [
      for (final f in files)
        if (File(f).existsSync()) f,
    ];
    if (existing.isEmpty) return;
    final loader = FontLoader(family);
    for (final file in existing) {
      final bytes = await File(file).readAsBytes();
      loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const noto = '/usr/share/fonts/truetype/noto';
  // Widgets that build a bare TextStyle (filter chips) fall back to
  // the default family, so register the Arabic faces under it too.
  await load('Roboto', [
    '$noto/NotoSans-Regular.ttf',
    '$noto/NotoSans-Medium.ttf',
    '$noto/NotoSans-SemiBold.ttf',
    '$noto/NotoSans-Bold.ttf',
    '$noto/NotoSansArabic-Regular.ttf',
    '$noto/NotoSansArabic-Medium.ttf',
    '$noto/NotoSansArabic-SemiBold.ttf',
    '$noto/NotoSansArabic-Bold.ttf',
  ]);
  await load('NotoSans', [
    '$noto/NotoSans-Regular.ttf',
    '$noto/NotoSans-Medium.ttf',
    '$noto/NotoSans-SemiBold.ttf',
    '$noto/NotoSans-Bold.ttf',
  ]);
  await load('NotoSansArabic', [
    '$noto/NotoSansArabic-Regular.ttf',
    '$noto/NotoSansArabic-Medium.ttf',
    '$noto/NotoSansArabic-SemiBold.ttf',
    '$noto/NotoSansArabic-Bold.ttf',
  ]);
  try {
    final data = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    final loader = FontLoader('MaterialIcons')..addFont(Future.syncValue(data));
    await loader.load();
  } on Exception {
    // Icons render as boxes without it; the run still produces shots.
  }
}

void main() {
  group('README screenshots', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await _loadFonts();
    });

    Future<void> pumpShot(
      WidgetTester tester, {
      required String route,
      required Widget page,
      Locale locale = const Locale('ar'),
      bool dark = false,
    }) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final authRepository = _MockAuthRepository();
      when(() => authRepository.sessionEnded)
          .thenAnswer((_) => const Stream.empty());
      final settings = AppSettings(locale: locale, isDark: dark);
      final settingsCubit = SettingsCubit(_FakeSettingsRepository(settings));
      await settingsCubit.load();

      final router = GoRouter(
        initialLocation: route,
        routes: [
          ShellRoute(
            builder: (context, state, child) => AdminShellPage(child: child),
            routes: [
              for (final path in const [
                '/overview',
                '/orders',
                '/products',
                '/offers',
                '/shipping',
                '/customers',
              ])
                GoRoute(
                  path: path,
                  builder: (context, state) =>
                      path == route ? page : const SizedBox.shrink(),
                ),
            ],
          ),
        ],
      );

      final baseTheme = dark ? AppTheme.dark() : AppTheme.light();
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
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: baseTheme.copyWith(
              navigationRailTheme: baseTheme.navigationRailTheme.copyWith(
                selectedLabelTextStyle: baseTheme
                    .navigationRailTheme
                    .selectedLabelTextStyle
                    ?.copyWith(
                      fontFamily: 'NotoSans',
                      fontFamilyFallback: const ['NotoSansArabic'],
                    ),
                unselectedLabelTextStyle: baseTheme
                    .navigationRailTheme
                    .unselectedLabelTextStyle
                    ?.copyWith(
                      fontFamily: 'NotoSans',
                      fontFamilyFallback: const ['NotoSansArabic'],
                    ),
              ),
              textTheme: baseTheme.textTheme.apply(
                fontFamily: 'NotoSans',
                fontFamilyFallback: const ['NotoSansArabic'],
              ),
            ),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> shoot(WidgetTester tester, String fileName) async {
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../../docs/screenshots/$fileName'),
      );
    }

    testWidgets('01 overview ar light', (tester) async {
      final repository = _MockOverviewRepository();
      when(() => repository.getOverview())
          .thenAnswer((_) async => Right(_stats()));
      await pumpShot(
        tester,
        route: '/overview',
        page: BlocProvider<OverviewCubit>(
          create: (_) =>
              OverviewCubit(getOverview: GetOverview(repository))..load(),
          child: const OverviewPage(),
        ),
      );
      await shoot(tester, '01-overview-ar-light.png');
    }, skip: !_generate);

    testWidgets('02 orders ar light', (tester) async {
      final repository = _MockOrdersRepository();
      when(() => repository.getOrders())
          .thenAnswer((_) async => Right(_orders));
      await pumpShot(
        tester,
        route: '/orders',
        page: BlocProvider<OrdersCubit>(
          create: (_) => OrdersCubit(getOrders: GetOrders(repository))..load(),
          child: const OrdersPage(),
        ),
      );
      await shoot(tester, '02-orders-ar-light.png');
    }, skip: !_generate);

    testWidgets('03 products ar light', (tester) async {
      final repository = _MockProductsRepository();
      registerFallbackValue(const ProductsQuery(page: 0));
      when(() => repository.getCategories())
          .thenAnswer((_) async => Right(_categories));
      when(() => repository.getProductsPage(any())).thenAnswer(
        (_) async => Right(
          ProductsPageResult(
            products: _products,
            totalCount: 55,
            page: 0,
            pageSize: 8,
            counts: const ProductStatusCounts(active: 52, inactive: 3),
          ),
        ),
      );
      await pumpShot(
        tester,
        route: '/products',
        page: BlocProvider<ProductsCubit>(
          create: (_) => ProductsCubit(
            getProducts: GetProducts(repository),
            repository: repository,
          )..load(),
          child: const ProductsPage(),
        ),
      );
      await shoot(tester, '03-products-ar-light.png');
    }, skip: !_generate);

    testWidgets('04 offers ar light', (tester) async {
      final repository = _MockOffersRepository();
      when(() => repository.getPromoCodes())
          .thenAnswer((_) async => Right(_promoCodes));
      await pumpShot(
        tester,
        route: '/offers',
        page: BlocProvider<OffersCubit>(
          create: (_) => OffersCubit(
            getPromoCodes: GetPromoCodes(repository),
            repository: repository,
          )..load(),
          child: const OffersPage(),
        ),
      );
      await shoot(tester, '04-offers-ar-light.png');
    }, skip: !_generate);

    testWidgets('05 customers ar light', (tester) async {
      final repository = _MockCustomersRepository();
      when(() => repository.getCustomers())
          .thenAnswer((_) async => Right(_customers));
      await pumpShot(
        tester,
        route: '/customers',
        page: BlocProvider<CustomersCubit>(
          create: (_) =>
              CustomersCubit(getCustomers: GetCustomers(repository))..load(),
          child: const CustomersPage(),
        ),
      );
      await shoot(tester, '05-customers-ar-light.png');
    }, skip: !_generate);

    testWidgets('06 overview en dark', (tester) async {
      final repository = _MockOverviewRepository();
      when(() => repository.getOverview())
          .thenAnswer((_) async => Right(_stats()));
      await pumpShot(
        tester,
        route: '/overview',
        locale: const Locale('en'),
        dark: true,
        page: BlocProvider<OverviewCubit>(
          create: (_) =>
              OverviewCubit(getOverview: GetOverview(repository))..load(),
          child: const OverviewPage(),
        ),
      );
      await shoot(tester, '06-overview-en-dark.png');
    }, skip: !_generate);
  });
}
