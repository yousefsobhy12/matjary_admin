import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_order_details.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/domain/usecases/update_order_status.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/pages/order_details_page.dart';
import 'package:matjary_admin/features/orders/presentation/pages/orders_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrdersRepository extends Mock implements OrdersRepository {}

Widget _app(Widget home) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: home,
  );
}

AdminOrderSummary _summary({
  String id = 'a1b2c3d4-0000-4000-8000-000000000001',
  OrderStatus status = OrderStatus.pending,
  String customerName = 'أحمد',
}) {
  return AdminOrderSummary(
    id: id,
    status: status,
    paymentMethod: OrderPaymentMethod.cashOnDelivery,
    total: 750,
    placedAt: DateTime(2026, 12, 17, 12),
    itemCount: 3,
    customerName: customerName,
  );
}

void main() {
  late _MockOrdersRepository repository;

  setUp(() {
    repository = _MockOrdersRepository();
  });

  testWidgets('orders page lists orders with filter chips in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => repository.getOrders()).thenAnswer(
      (_) async => Right([
        _summary(),
        _summary(
          id: 'f9e8d7c6-0000-4000-8000-000000000002',
          status: OrderStatus.delivered,
          customerName: 'سارة',
        ),
      ]),
    );

    await tester.pumpWidget(
      _app(
        BlocProvider<OrdersCubit>(
          create: (_) => OrdersCubit(getOrders: GetOrders(repository))..load(),
          child: const OrdersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الطلبات'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('سارة'), findsOneWidget);
    expect(find.textContaining('#A1B2C3D4'), findsOneWidget);
    expect(find.textContaining('الكل (2)'), findsOneWidget);
    expect(find.textContaining('بانتظار التأكيد (1)'), findsOneWidget);
    expect(find.textContaining('750'), findsWidgets);

    // The selected filter chip is filled with the brand indigo.
    final selectedChip = tester
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .singleWhere((chip) => chip.selected);
    expect(selectedChip.selectedColor, AppColors.light.primary);
    expect(selectedChip.checkmarkColor, AppColors.light.onPrimary);

    // Filtering to delivered hides the pending order.
    await tester.tap(find.textContaining('اتسلّم (1)'));
    await tester.pumpAndSettle();
    expect(find.text('سارة'), findsOneWidget);
    expect(find.text('أحمد'), findsNothing);
  });

  testWidgets('details page shows items, totals and the next action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => repository.getOrderDetails(any())).thenAnswer(
      (_) async => Right(
        AdminOrderDetails(
          id: 'a1b2c3d4-0000-4000-8000-000000000001',
          status: OrderStatus.pending,
          paymentMethod: OrderPaymentMethod.cashOnDelivery,
          subtotal: 700,
          discountAmount: 0,
          shippingFee: 50,
          total: 750,
          placedAt: DateTime(2026, 12, 17, 12),
          address: const ShippingAddressSnapshot(
            recipientName: 'أحمد',
            phone: '01012345678',
            governorateAr: 'القاهرة',
            governorateEn: 'Cairo',
            city: 'مدينة نصر',
            street: 'شارع الطيران',
          ),
          items: const [
            OrderItemLine(
              nameAr: 'سماعات',
              nameEn: 'Headphones',
              unitPrice: 350,
              quantity: 2,
              lineTotal: 700,
            ),
          ],
          customerName: 'أحمد',
          payment: const OrderPayment(
            method: OrderPaymentMethod.cashOnDelivery,
            status: OrderPaymentStatus.pending,
            amount: 750,
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      _app(
        BlocProvider<OrderDetailsCubit>(
          create: (_) => OrderDetailsCubit(
            orderId: 'a1b2c3d4-0000-4000-8000-000000000001',
            getOrderDetails: GetOrderDetails(repository),
            updateOrderStatus: UpdateOrderStatus(repository),
          )..load(),
          child: const OrderDetailsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#A1B2C3D4'), findsOneWidget);
    expect(find.text('تأكيد الطلب'), findsOneWidget);
    expect(find.text('إلغاء الطلب'), findsOneWidget);
    expect(find.text('سماعات'), findsOneWidget);
    expect(find.text('منتجات الطلب'), findsOneWidget);
    expect(find.text('الدفع والإجماليات'), findsOneWidget);
    expect(find.text('الدفع عند الاستلام'), findsWidgets);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('لسه مفيش تتبع. بيبدأ لما الطلب يتأكد.'), findsOneWidget);

    // Cancel stays outlined, with the confirm button's radius and
    // an indigo border; its label keeps the error color.
    final cancelButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'إلغاء الطلب'),
    );
    final cancelStyle = cancelButton.style!;
    final side = cancelStyle.side!.resolve(<WidgetState>{})!;
    expect(side.color, AppColors.light.primary);
    expect(side.width, 1.5);
    final shape =
        cancelStyle.shape!.resolve(<WidgetState>{})! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(12));
    expect(
      cancelStyle.foregroundColor!.resolve(<WidgetState>{}),
      AppColors.light.error,
    );
  });

  testWidgets('unpaid online order cannot be confirmed from details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => repository.getOrderDetails(any())).thenAnswer(
      (_) async => Right(
        AdminOrderDetails(
          id: 'a1b2c3d4-0000-4000-8000-000000000001',
          status: OrderStatus.pending,
          paymentMethod: OrderPaymentMethod.card,
          subtotal: 700,
          discountAmount: 0,
          shippingFee: 50,
          total: 750,
          placedAt: DateTime(2026, 12, 17, 12),
          address: const ShippingAddressSnapshot(),
          items: const [],
          payment: const OrderPayment(
            method: OrderPaymentMethod.card,
            status: OrderPaymentStatus.pending,
            amount: 750,
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      _app(
        BlocProvider<OrderDetailsCubit>(
          create: (_) => OrderDetailsCubit(
            orderId: 'a1b2c3d4-0000-4000-8000-000000000001',
            getOrderDetails: GetOrderDetails(repository),
            updateOrderStatus: UpdateOrderStatus(repository),
          )..load(),
          child: const OrderDetailsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final confirmButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'تأكيد الطلب'),
    );
    expect(confirmButton.onPressed, isNull);
    expect(find.textContaining('لسه ما اتدفعش'), findsOneWidget);
  });
}
