import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';

AdminOrderSummary _order({
  String id = 'a1b2c3d4-0000-4000-8000-000000000001',
  OrderStatus status = OrderStatus.pending,
  String? customerName = 'Ahmed',
}) {
  return AdminOrderSummary(
    id: id,
    status: status,
    paymentMethod: OrderPaymentMethod.cashOnDelivery,
    total: 150,
    placedAt: DateTime(2026, 12, 17),
    itemCount: 2,
    customerName: customerName,
  );
}

AdminOrderDetails _details({
  OrderStatus status = OrderStatus.pending,
  OrderPaymentMethod method = OrderPaymentMethod.card,
  OrderPaymentStatus? paymentStatus = OrderPaymentStatus.pending,
}) {
  return AdminOrderDetails(
    id: 'a1b2c3d4-0000-4000-8000-000000000001',
    status: status,
    paymentMethod: method,
    subtotal: 100,
    discountAmount: 0,
    shippingFee: 50,
    total: 150,
    placedAt: DateTime(2026, 12, 17),
    address: const ShippingAddressSnapshot(),
    items: const [],
    payment: paymentStatus == null
        ? null
        : OrderPayment(method: method, status: paymentStatus, amount: 150),
  );
}

void main() {
  group('order transitions mirror the RPC guard', () {
    test('forward steps follow the lifecycle', () {
      expect(OrderStatus.pending.nextStatus, OrderStatus.confirmed);
      expect(OrderStatus.confirmed.nextStatus, OrderStatus.preparing);
      expect(OrderStatus.preparing.nextStatus, OrderStatus.shipped);
      expect(OrderStatus.shipped.nextStatus, OrderStatus.delivered);
      expect(OrderStatus.delivered.nextStatus, isNull);
      expect(OrderStatus.cancelled.nextStatus, isNull);
    });

    test('cancel is allowed only before shipping', () {
      expect(OrderStatus.pending.canCancel, isTrue);
      expect(OrderStatus.confirmed.canCancel, isTrue);
      expect(OrderStatus.preparing.canCancel, isTrue);
      expect(OrderStatus.shipped.canCancel, isFalse);
      expect(OrderStatus.delivered.canCancel, isFalse);
      expect(OrderStatus.cancelled.canCancel, isFalse);
    });
  });

  group('filterOrders', () {
    final orders = [
      _order(),
      _order(
        id: 'f9e8d7c6-0000-4000-8000-000000000002',
        status: OrderStatus.delivered,
        customerName: 'Sara',
      ),
      _order(
        id: '12345678-0000-4000-8000-000000000003',
        status: OrderStatus.pending,
        customerName: null,
      ),
    ];

    test('no filter or query returns everything', () {
      expect(filterOrders(orders), hasLength(3));
    });

    test('status filter keeps only that status', () {
      final result = filterOrders(orders, status: OrderStatus.pending);
      expect(result.map((o) => o.shortId), ['#A1B2C3D4', '#12345678']);
    });

    test('search matches customer name case-insensitively', () {
      expect(filterOrders(orders, query: 'sara').single.customerName, 'Sara');
      expect(filterOrders(orders, query: 'AHM').single.customerName, 'Ahmed');
    });

    test('search matches short id with or without the hash', () {
      expect(filterOrders(orders, query: '#a1b2').single.shortId, '#A1B2C3D4');
      expect(
        filterOrders(orders, query: 'F9E8D7C6').single.shortId,
        '#F9E8D7C6',
      );
    });

    test('search matches a full uuid fragment', () {
      expect(
        filterOrders(orders, query: '000000000003').single.shortId,
        '#12345678',
      );
    });

    test('filter and search combine', () {
      expect(
        filterOrders(orders, status: OrderStatus.delivered, query: 'ahmed'),
        isEmpty,
      );
    });
  });

  group('isAwaitingPayment', () {
    test('pending unpaid online order waits for the webhook', () {
      expect(_details().isAwaitingPayment, isTrue);
      expect(_details(paymentStatus: null).isAwaitingPayment, isTrue);
    });

    test('paid, COD and already-confirmed orders do not wait', () {
      expect(
        _details(paymentStatus: OrderPaymentStatus.paid).isAwaitingPayment,
        isFalse,
      );
      expect(
        _details(method: OrderPaymentMethod.cashOnDelivery).isAwaitingPayment,
        isFalse,
      );
      expect(
        _details(status: OrderStatus.confirmed).isAwaitingPayment,
        isFalse,
      );
    });
  });
}
