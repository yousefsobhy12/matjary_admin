import 'package:matjary_admin/features/overview/data/models/overview_models.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads the overview numbers from the Matjary tables. Read-only: the
/// admin read policies from S1 cover orders/profiles, and products are
/// already public-read for active rows. No writes happen in S2.
class SupabaseOverviewDataSource {
  SupabaseOverviewDataSource(this._client);

  final SupabaseClient _client;

  static const int _latestOrdersLimit = 8;
  static const int _lowStockLimit = 8;

  Future<OverviewStats> fetchOverview({DateTime? now}) async {
    final currentTime = now ?? DateTime.now();
    final windowStart = overviewWindowStart(currentTime);

    // Independent reads run together; the customer names for the latest
    // orders depend on that list, so they follow it.
    final results = await Future.wait<Object>([
      _recentOrders(windowStart),
      _ordersByStatus(),
      _latestOrderRows(),
      _lowStockProducts(),
    ]);

    final latestRows = results[2] as List<Map<String, dynamic>>;
    final customerNames = await _customerNames(latestRows);

    return computeOverviewStats(
      recentOrders: results[0] as List<OrderRecord>,
      ordersByStatus: results[1] as Map<OrderStatus, int>,
      latestOrders: [
        for (final row in latestRows)
          latestOrderFromMap(
            row,
            customerName: customerNames[row['user_id'] as String?],
          ),
      ],
      lowStockProducts: results[3] as List<LowStockProduct>,
      now: currentTime,
    );
  }

  /// Orders inside the aggregation window (month + chart), newest first.
  Future<List<OrderRecord>> _recentOrders(DateTime windowStart) async {
    final rows = await _client
        .from('orders')
        .select('id, status, total, placed_at')
        .gte('placed_at', windowStart.toUtc().toIso8601String())
        .order('placed_at', ascending: false);
    return [for (final row in rows) orderRecordFromMap(row)];
  }

  /// All-time counts per status, as head-only count queries so no order
  /// rows travel just to be counted.
  Future<Map<OrderStatus, int>> _ordersByStatus() async {
    final counts = await Future.wait([
      for (final status in OrderStatus.values)
        _client
            .from('orders')
            .select('id')
            .eq('status', status.name)
            .count(CountOption.exact),
    ]);
    return {
      for (var i = 0; i < OrderStatus.values.length; i++)
        OrderStatus.values[i]: counts[i].count,
    };
  }

  Future<List<Map<String, dynamic>>> _latestOrderRows() {
    return _client
        .from('orders')
        .select('id, status, total, placed_at, user_id')
        .order('placed_at', ascending: false)
        .limit(_latestOrdersLimit);
  }

  /// `orders.user_id` points at `auth.users`, not `profiles`, so names
  /// come from a second lookup keyed by the same ids.
  Future<Map<String, String>> _customerNames(
    List<Map<String, dynamic>> orderRows,
  ) async {
    final userIds = {
      for (final row in orderRows)
        if (row['user_id'] is String) row['user_id'] as String,
    };
    if (userIds.isEmpty) return const {};
    final rows = await _client
        .from('profiles')
        .select('id, full_name')
        .inFilter('id', userIds.toList());
    return {
      for (final row in rows)
        if (row['full_name'] is String &&
            (row['full_name'] as String).isNotEmpty)
          row['id'] as String: row['full_name'] as String,
    };
  }

  Future<List<LowStockProduct>> _lowStockProducts() async {
    final rows = await _client
        .from('products')
        .select('id, name_ar, name_en, stock, price')
        .eq('is_active', true)
        .lte('stock', OverviewStats.lowStockThreshold)
        .order('stock', ascending: true)
        .limit(_lowStockLimit);
    return [for (final row in rows) lowStockProductFromMap(row)];
  }
}
