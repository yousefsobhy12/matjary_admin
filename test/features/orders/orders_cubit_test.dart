import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/domain/repositories/orders_repository.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_order_details.dart';
import 'package:matjary_admin/features/orders/domain/usecases/get_orders.dart';
import 'package:matjary_admin/features/orders/domain/usecases/update_order_status.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_state.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrdersRepository extends Mock implements OrdersRepository {}

AdminOrderSummary _summary({
  OrderStatus status = OrderStatus.pending,
  String customerName = 'Ahmed',
}) {
  return AdminOrderSummary(
    id: 'a1b2c3d4-0000-4000-8000-000000000001',
    status: status,
    paymentMethod: OrderPaymentMethod.cashOnDelivery,
    total: 150,
    placedAt: DateTime(2026, 12, 17),
    itemCount: 2,
    customerName: customerName,
  );
}

AdminOrderDetails _details({OrderStatus status = OrderStatus.pending}) {
  return AdminOrderDetails(
    id: 'a1b2c3d4-0000-4000-8000-000000000001',
    status: status,
    paymentMethod: OrderPaymentMethod.cashOnDelivery,
    subtotal: 100,
    discountAmount: 0,
    shippingFee: 50,
    total: 150,
    placedAt: DateTime(2026, 12, 17),
    address: const ShippingAddressSnapshot(),
    items: const [],
  );
}

void main() {
  late _MockOrdersRepository repository;

  setUp(() {
    repository = _MockOrdersRepository();
  });

  group('OrdersCubit', () {
    OrdersCubit buildCubit() => OrdersCubit(getOrders: GetOrders(repository));

    blocTest<OrdersCubit, OrdersState>(
      'load emits loading then loaded with the orders',
      build: () {
        when(() => repository.getOrders())
            .thenAnswer((_) async => Right([_summary()]));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrdersState(status: OrdersStatus.loading),
        OrdersState(status: OrdersStatus.loaded, orders: [_summary()]),
      ],
    );

    blocTest<OrdersCubit, OrdersState>(
      'first load failure emits failure with the typed failure',
      build: () {
        when(() => repository.getOrders())
            .thenAnswer((_) async => const Left(NetworkFailure()));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrdersState(status: OrdersStatus.loading),
        const OrdersState(
          status: OrdersStatus.failure,
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<OrdersCubit, OrdersState>(
      'filter and search narrow the visible orders',
      build: buildCubit,
      seed: () => OrdersState(
        status: OrdersStatus.loaded,
        orders: [
          _summary(),
          _summary(status: OrderStatus.delivered, customerName: 'Sara'),
        ],
      ),
      act: (cubit) {
        cubit.setStatusFilter(OrderStatus.delivered);
        cubit.setQuery('sara');
      },
      verify: (cubit) {
        expect(cubit.state.visibleOrders, hasLength(1));
        expect(cubit.state.visibleOrders.single.customerName, 'Sara');
        expect(cubit.state.countFor(null), 2);
        expect(cubit.state.countFor(OrderStatus.pending), 1);
      },
    );
  });

  group('OrderDetailsCubit', () {
    OrderDetailsCubit buildCubit() => OrderDetailsCubit(
      orderId: 'a1b2c3d4-0000-4000-8000-000000000001',
      getOrderDetails: GetOrderDetails(repository),
      updateOrderStatus: UpdateOrderStatus(repository),
    );

    blocTest<OrderDetailsCubit, OrderDetailsState>(
      'load emits loading then loaded with the details',
      build: () {
        when(() => repository.getOrderDetails(any()))
            .thenAnswer((_) async => Right(_details()));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        const OrderDetailsState(status: OrderDetailsStatus.loading),
        OrderDetailsState(
          status: OrderDetailsStatus.loaded,
          details: _details(),
        ),
      ],
    );

    blocTest<OrderDetailsCubit, OrderDetailsState>(
      'successful status change reloads and reports the new status',
      build: () {
        when(() => repository.updateOrderStatus(any(), OrderStatus.confirmed))
            .thenAnswer((_) async => const Right(OrderStatus.confirmed));
        when(() => repository.getOrderDetails(any())).thenAnswer(
          (_) async => Right(_details(status: OrderStatus.confirmed)),
        );
        return buildCubit();
      },
      seed: () => OrderDetailsState(
        status: OrderDetailsStatus.loaded,
        details: _details(),
      ),
      act: (cubit) => cubit.updateStatus(OrderStatus.confirmed),
      verify: (cubit) {
        expect(cubit.state.isUpdating, isFalse);
        expect(cubit.state.details?.status, OrderStatus.confirmed);
        expect(cubit.state.lastAppliedStatus, OrderStatus.confirmed);
        expect(cubit.state.actionFailure, isNull);
      },
    );

    blocTest<OrderDetailsCubit, OrderDetailsState>(
      'failed status change keeps details and surfaces the failure',
      build: () {
        when(() => repository.updateOrderStatus(any(), OrderStatus.confirmed))
            .thenAnswer((_) async => const Left(OrderNotPaidFailure()));
        when(() => repository.getOrderDetails(any()))
            .thenAnswer((_) async => Right(_details()));
        return buildCubit();
      },
      seed: () => OrderDetailsState(
        status: OrderDetailsStatus.loaded,
        details: _details(),
      ),
      act: (cubit) => cubit.updateStatus(OrderStatus.confirmed),
      verify: (cubit) {
        expect(cubit.state.isUpdating, isFalse);
        expect(cubit.state.details?.status, OrderStatus.pending);
        expect(cubit.state.actionFailure, const OrderNotPaidFailure());
        expect(cubit.state.lastAppliedStatus, isNull);
      },
    );
  });
}
