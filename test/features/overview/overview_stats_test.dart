import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/features/overview/data/models/overview_models.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

OrderRecord order(
  String id,
  OrderStatus status,
  double total,
  DateTime placedAt,
) {
  return OrderRecord(id: id, status: status, total: total, placedAt: placedAt);
}

void main() {
  // Fixed "now": Wednesday 17 Dec 2026, mid-afternoon local time.
  final now = DateTime(2026, 12, 17, 15, 30);

  OverviewStats compute(List<OrderRecord> orders) {
    return computeOverviewStats(
      recentOrders: orders,
      ordersByStatus: const {OrderStatus.pending: 2, OrderStatus.delivered: 5},
      latestOrders: const [],
      lowStockProducts: const [],
      now: now,
    );
  }

  group('computeOverviewStats', () {
    test('sums today and this month, excluding cancelled orders', () {
      final stats = compute([
        order('a', OrderStatus.delivered, 100, DateTime(2026, 12, 17, 9)),
        order('b', OrderStatus.pending, 50, DateTime(2026, 12, 17, 12)),
        order('c', OrderStatus.cancelled, 999, DateTime(2026, 12, 17, 13)),
        order('d', OrderStatus.shipped, 200, DateTime(2026, 12, 2, 10)),
        // Previous month: inside the chart window, outside the month.
        order('e', OrderStatus.delivered, 70, DateTime(2026, 11, 30, 10)),
      ]);

      expect(stats.salesToday, 150);
      expect(stats.ordersToday, 2);
      expect(stats.salesThisMonth, 350);
    });

    test('daily sales cover 14 zero-filled days ending today', () {
      final stats = compute([
        order('a', OrderStatus.delivered, 100, DateTime(2026, 12, 17, 9)),
        order('b', OrderStatus.delivered, 40, DateTime(2026, 12, 4, 9)),
        // 15 days ago: outside the chart.
        order('c', OrderStatus.delivered, 500, DateTime(2026, 12, 2, 9)),
      ]);

      expect(stats.dailySales, hasLength(OverviewStats.chartDays));
      expect(stats.dailySales.first.day, DateTime(2026, 12, 4));
      expect(stats.dailySales.first.total, 40);
      expect(stats.dailySales.last.day, DateTime(2026, 12, 17));
      expect(stats.dailySales.last.total, 100);
      expect(stats.dailySales.last.ordersCount, 1);
      expect(stats.dailySales.where((day) => day.total == 0), hasLength(12));
    });

    test('orders by status is zero-filled for every status', () {
      final stats = compute(const []);

      expect(stats.ordersByStatus, hasLength(OrderStatus.values.length));
      expect(stats.pendingOrders, 2);
      expect(stats.ordersByStatus[OrderStatus.shipped], 0);
      expect(stats.totalOrders, 7);
      expect(stats.salesToday, 0);
      expect(stats.salesThisMonth, 0);
    });
  });

  group('overviewWindowStart', () {
    test('early in a month the chart reaches into the previous month', () {
      expect(
        overviewWindowStart(DateTime(2026, 12, 3, 10)),
        DateTime(2026, 11, 20),
      );
    });

    test('later in a month the month start wins', () {
      expect(
        overviewWindowStart(DateTime(2026, 12, 20, 10)),
        DateTime(2026, 12),
      );
    });
  });

  group('overview models', () {
    test('parse numeric columns arriving as strings', () {
      final record = orderRecordFromMap({
        'id': 'abc',
        'status': 'shipped',
        'total': '1234.50',
        'placed_at': '2026-12-17T10:00:00Z',
      });

      expect(record.status, OrderStatus.shipped);
      expect(record.total, 1234.5);
      expect(record.placedAt.isUtc, isFalse);
    });

    test('unknown status falls back to pending', () {
      expect(OrderStatus.fromString('refunded'), OrderStatus.pending);
      expect(OrderStatus.fromString(null), OrderStatus.pending);
    });

    test('latest order short id and low-stock parsing', () {
      final latest = latestOrderFromMap({
        'id': 'a1b2c3d4e5f6',
        'status': 'pending',
        'total': 250,
        'placed_at': '2026-12-17T10:00:00Z',
      }, customerName: 'Ahmed');
      expect(latest.shortId, '#A1B2C3D4');
      expect(latest.customerName, 'Ahmed');

      final product = lowStockProductFromMap({
        'id': 'p1',
        'name_ar': 'سماعات',
        'name_en': 'Headphones',
        'stock': 3,
        'price': '499.99',
      });
      expect(product.nameFor('ar'), 'سماعات');
      expect(product.nameFor('en'), 'Headphones');
      expect(product.stock, 3);
      expect(product.price, 499.99);
    });
  });
}
