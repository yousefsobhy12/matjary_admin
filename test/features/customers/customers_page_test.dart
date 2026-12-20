import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/domain/repositories/customers_repository.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customer_details.dart';
import 'package:matjary_admin/features/customers/domain/usecases/get_customers.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customers_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customer_details_page.dart';
import 'package:matjary_admin/features/customers/presentation/pages/customers_page.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:mocktail/mocktail.dart';

class _MockCustomersRepository extends Mock implements CustomersRepository {}

AdminCustomer _customer({
  String id = 'c1',
  String? name = 'سارة أحمد',
  String? phone = '01001234567',
  int orderCount = 3,
  double totalSpend = 2450,
}) {
  return AdminCustomer(
    id: id,
    name: name,
    phone: phone,
    registeredAt: DateTime(2026, 12, 1),
    orderCount: orderCount,
    totalSpend: totalSpend,
    lastOrderAt: DateTime(2026, 12, 18),
  );
}

AdminCustomerDetails _details() {
  return AdminCustomerDetails(
    customer: _customer(),
    addresses: const [
      CustomerAddress(
        id: 'a1',
        label: 'المنزل',
        recipientName: 'سارة أحمد',
        phone: '01001234567',
        governorateCode: 'cairo',
        governorateAr: 'القاهرة',
        governorateEn: 'Cairo',
        city: 'مدينة نصر',
        street: 'شارع مصطفى النحاس',
        building: '12',
        apartment: '5',
        isDefault: true,
      ),
    ],
    orders: [
      AdminOrderSummary(
        id: 'abcd1234-0000-0000-0000-000000000000',
        status: OrderStatus.delivered,
        paymentMethod: OrderPaymentMethod.cashOnDelivery,
        total: 1250,
        placedAt: DateTime(2026, 12, 18, 14, 30),
        itemCount: 2,
        customerName: 'سارة أحمد',
      ),
    ],
  );
}

void main() {
  late _MockCustomersRepository repository;

  setUp(() => repository = _MockCustomersRepository());

  Widget app({Locale locale = const Locale('ar'), bool dark = false}) {
    final router = GoRouter(
      initialLocation: '/customers',
      routes: [
        GoRoute(
          path: '/customers',
          builder: (context, state) => BlocProvider<CustomersCubit>(
            create: (_) =>
                CustomersCubit(getCustomers: GetCustomers(repository))..load(),
            child: const CustomersPage(),
          ),
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) => BlocProvider<CustomerDetailsCubit>(
                create: (_) => CustomerDetailsCubit(
                  customerId: state.pathParameters['id']!,
                  getCustomerDetails: GetCustomerDetails(repository),
                )..load(),
                child: const CustomerDetailsPage(),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (context, state) =>
              Scaffold(body: Text('order ${state.pathParameters['id']}')),
        ),
      ],
    );
    return MaterialApp.router(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: router,
    );
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Size size = const Size(1400, 1000),
    Locale locale = const Locale('ar'),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(locale: locale, dark: dark));
    await tester.pumpAndSettle();
  }

  testWidgets('list shows customers with stats and searches by phone', (
    tester,
  ) async {
    when(() => repository.getCustomers()).thenAnswer(
      (_) async => Right([
        _customer(),
        _customer(
          id: 'c2',
          name: 'عمر خالد',
          phone: '01119876543',
          orderCount: 1,
          totalSpend: 600,
        ),
        _customer(
          id: 'c3',
          name: null,
          phone: null,
          orderCount: 0,
          totalSpend: 0,
        ),
      ]),
    );

    await pumpApp(tester);

    expect(find.text('العملاء'), findsWidgets);
    expect(find.text('سارة أحمد'), findsOneWidget);
    expect(find.text('عمر خالد'), findsOneWidget);
    expect(find.text('عميل من دون اسم'), findsOneWidget);
    expect(find.text('لم يُضف رقم هاتف'), findsOneWidget);
    expect(find.textContaining('2,450'), findsWidgets);
    expect(find.text('لا يشمل الطلبات الملغاة.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '0111987');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text('سارة أحمد'), findsNothing);
    expect(find.text('عمر خالد'), findsOneWidget);
  });

  testWidgets('empty list and load error states render with retry', (
    tester,
  ) async {
    when(() => repository.getCustomers())
        .thenAnswer((_) async => const Right([]));
    await pumpApp(tester);
    expect(find.textContaining('لا يوجد عملاء مسجلون بعد'), findsOneWidget);

    when(() => repository.getCustomers())
        .thenAnswer((_) async => const Left(UnexpectedFailure('boom detail')));
    await pumpApp(tester);
    expect(find.textContaining('boom detail'), findsOneWidget);
    expect(find.text('حاول مرة أخرى'), findsOneWidget);
  });

  testWidgets('tapping a customer opens details with address and orders', (
    tester,
  ) async {
    when(() => repository.getCustomers())
        .thenAnswer((_) async => Right([_customer()]));
    when(() => repository.getCustomerDetails('c1'))
        .thenAnswer((_) async => Right(_details()));

    await pumpApp(tester);
    await tester.tap(find.text('سارة أحمد'));
    await tester.pumpAndSettle();

    expect(find.text('العودة إلى العملاء'), findsOneWidget);
    expect(find.text('عناوين العميل'), findsOneWidget);
    expect(find.text('المنزل'), findsOneWidget);
    expect(find.text('الافتراضي'), findsOneWidget);
    expect(find.textContaining('القاهرة'), findsOneWidget);
    expect(find.text('طلبات العميل'), findsOneWidget);
    expect(find.text('#ABCD1234'), findsOneWidget);

    await tester.tap(find.text('#ABCD1234'));
    await tester.pumpAndSettle();
    expect(
      find.text('order abcd1234-0000-0000-0000-000000000000'),
      findsOneWidget,
    );
  });

  testWidgets('details empty states and not-found error render', (
    tester,
  ) async {
    when(() => repository.getCustomers())
        .thenAnswer((_) async => Right([_customer()]));
    when(() => repository.getCustomerDetails('c1')).thenAnswer(
      (_) async => Right(
        AdminCustomerDetails(
          customer: _customer(orderCount: 0, totalSpend: 0),
          addresses: const [],
          orders: const [],
        ),
      ),
    );

    await pumpApp(tester);
    await tester.tap(find.text('سارة أحمد'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد عناوين محفوظة لهذا العميل بعد.'), findsOneWidget);
    expect(find.text('لا توجد طلبات لهذا العميل بعد.'), findsOneWidget);

    when(() => repository.getCustomerDetails('c1'))
        .thenAnswer((_) async => const Left(CustomerNotFoundFailure()));
    await pumpApp(tester);
    await tester.tap(find.text('سارة أحمد'));
    await tester.pumpAndSettle();
    expect(find.text('هذا العميل لم يعد موجوداً.'), findsOneWidget);
  });

  testWidgets('english dark narrow layout does not overflow', (tester) async {
    when(() => repository.getCustomers()).thenAnswer(
      (_) async => Right([
        _customer(name: 'Sara Ahmed With A Long Name'),
        _customer(id: 'c2', name: 'Omar Khaled', phone: '01119876543'),
      ]),
    );
    when(() => repository.getCustomerDetails('c1'))
        .thenAnswer((_) async => Right(_details()));

    await pumpApp(
      tester,
      size: const Size(480, 900),
      locale: const Locale('en'),
      dark: true,
    );
    expect(find.text('Customers'), findsWidgets);
    expect(find.text('Total spend'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Sara Ahmed With A Long Name'));
    await tester.pumpAndSettle();
    expect(find.text('Customer addresses'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
