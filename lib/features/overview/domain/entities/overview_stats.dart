import 'package:equatable/equatable.dart';

/// Order lifecycle states, mirroring the `order_status` enum in the
/// Matjary database. Unknown values from the server fall back to
/// [OrderStatus.pending] so a new backend state never crashes the page.
enum OrderStatus {
  pending,
  confirmed,
  preparing,
  shipped,
  delivered,
  cancelled;

  static OrderStatus fromString(String? value) {
    return OrderStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => OrderStatus.pending,
    );
  }
}

/// One order row reduced to what the overview aggregation needs.
class OrderRecord extends Equatable {
  const OrderRecord({
    required this.id,
    required this.status,
    required this.total,
    required this.placedAt,
  });

  final String id;
  final OrderStatus status;

  /// Order total in EGP, shipping included (as stored on the order).
  final double total;

  /// Placement time in local time.
  final DateTime placedAt;

  @override
  List<Object?> get props => [id, status, total, placedAt];
}

/// A recent order as shown in the "latest orders" list.
class LatestOrder extends Equatable {
  const LatestOrder({
    required this.id,
    required this.status,
    required this.total,
    required this.placedAt,
    this.customerName,
  });

  final String id;
  final OrderStatus status;
  final double total;
  final DateTime placedAt;
  final String? customerName;

  /// Short human reference, e.g. `#A1B2C3D4`.
  String get shortId => '#${id.substring(0, 8).toUpperCase()}';

  @override
  List<Object?> get props => [id, status, total, placedAt, customerName];
}

/// An active product whose stock is at or below the low-stock threshold.
class LowStockProduct extends Equatable {
  const LowStockProduct({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.stock,
    required this.price,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final int stock;
  final double price;

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, nameAr, nameEn, stock, price];
}

/// Sales total for one calendar day (local time).
class DailySales extends Equatable {
  const DailySales({
    required this.day,
    required this.total,
    required this.ordersCount,
  });

  /// Local midnight of the day.
  final DateTime day;
  final double total;
  final int ordersCount;

  @override
  List<Object?> get props => [day, total, ordersCount];
}

/// Everything the overview page renders, already aggregated.
class OverviewStats extends Equatable {
  const OverviewStats({
    required this.salesToday,
    required this.salesThisMonth,
    required this.ordersToday,
    required this.ordersByStatus,
    required this.dailySales,
    required this.latestOrders,
    required this.lowStockProducts,
  });

  final double salesToday;
  final double salesThisMonth;
  final int ordersToday;

  /// All-time order counts per status (every status present, zero-filled).
  final Map<OrderStatus, int> ordersByStatus;

  /// Last [OverviewStats.chartDays] days, oldest first, zero-filled.
  final List<DailySales> dailySales;

  final List<LatestOrder> latestOrders;
  final List<LowStockProduct> lowStockProducts;

  static const int chartDays = 14;

  /// Stock at or below this counts as "running low".
  static const int lowStockThreshold = 5;

  int get pendingOrders => ordersByStatus[OrderStatus.pending] ?? 0;

  int get totalOrders =>
      ordersByStatus.values.fold(0, (sum, count) => sum + count);

  @override
  List<Object?> get props => [
    salesToday,
    salesThisMonth,
    ordersToday,
    ordersByStatus,
    dailySales,
    latestOrders,
    lowStockProducts,
  ];
}

/// The earliest local moment the overview queries must cover: the start
/// of this month, or [OverviewStats.chartDays] days ago, whichever is
/// earlier (early in a month the chart reaches into the previous one).
DateTime overviewWindowStart(DateTime now) {
  final monthStart = DateTime(now.year, now.month);
  final today = DateTime(now.year, now.month, now.day);
  final chartStart = today.subtract(
    const Duration(days: OverviewStats.chartDays - 1),
  );
  return chartStart.isBefore(monthStart) ? chartStart : monthStart;
}

/// Pure aggregation, kept out of the data source so it is unit-testable
/// without Supabase. Sales exclude cancelled orders; [recentOrders] must
/// cover [overviewWindowStart] up to [now], in local time.
OverviewStats computeOverviewStats({
  required List<OrderRecord> recentOrders,
  required Map<OrderStatus, int> ordersByStatus,
  required List<LatestOrder> latestOrders,
  required List<LowStockProduct> lowStockProducts,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final monthStart = DateTime(now.year, now.month);

  var salesToday = 0.0;
  var salesThisMonth = 0.0;
  var ordersToday = 0;
  final byDay = <DateTime, ({double total, int count})>{};

  for (final order in recentOrders) {
    if (order.status == OrderStatus.cancelled) continue;
    final day = DateTime(
      order.placedAt.year,
      order.placedAt.month,
      order.placedAt.day,
    );
    if (!day.isBefore(monthStart)) salesThisMonth += order.total;
    if (day == today) {
      salesToday += order.total;
      ordersToday++;
    }
    final current = byDay[day] ?? (total: 0.0, count: 0);
    byDay[day] = (total: current.total + order.total, count: current.count + 1);
  }

  final dailySales = [
    for (var i = OverviewStats.chartDays - 1; i >= 0; i--)
      () {
        final day = today.subtract(Duration(days: i));
        final entry = byDay[day];
        return DailySales(
          day: day,
          total: entry?.total ?? 0,
          ordersCount: entry?.count ?? 0,
        );
      }(),
  ];

  return OverviewStats(
    salesToday: salesToday,
    salesThisMonth: salesThisMonth,
    ordersToday: ordersToday,
    ordersByStatus: {
      for (final status in OrderStatus.values)
        status: ordersByStatus[status] ?? 0,
    },
    dailySales: dailySales,
    latestOrders: latestOrders,
    lowStockProducts: lowStockProducts,
  );
}
