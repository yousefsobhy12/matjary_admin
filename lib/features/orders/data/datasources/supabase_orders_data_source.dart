import 'package:matjary_admin/features/orders/data/models/order_models.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Orders reads through the S1/S3 admin read policies, and the one
/// write through the `admin_update_order_status` RPC (security
/// definer, admin-checked, legal transitions only). The dashboard
/// never updates the orders table directly -- it has no UPDATE grant.
class SupabaseOrdersDataSource {
  SupabaseOrdersDataSource(this._client);

  final SupabaseClient _client;

  static const int _ordersLimit = 200;
  static const String _imageBucket = 'product-images';

  String? _imageUrlFor(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return _client.storage.from(_imageBucket).getPublicUrl(path);
  }

  Future<List<AdminOrderSummary>> fetchOrders() async {
    final rows = await _client
        .from('orders')
        .select(
          'id, user_id, status, payment_method, total, placed_at, '
          'order_items(quantity)',
        )
        .order('placed_at', ascending: false)
        .limit(_ordersLimit);
    final names = await _customerNames(rows);
    return [
      for (final row in rows)
        orderSummaryFromMap(row, customerName: names[row['user_id']]),
    ];
  }

  /// `orders.user_id` points at `auth.users`, not `profiles`, so
  /// names come from a second lookup keyed by the same ids.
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

  Future<AdminOrderDetails> fetchOrderDetails(String orderId) async {
    final order = await _client
        .from('orders')
        .select(
          'id, user_id, status, payment_method, subtotal, '
          'discount_amount, shipping_fee, total, promo_code, '
          'shipping_address, notes, placed_at',
        )
        .eq('id', orderId)
        .maybeSingle();
    if (order == null) {
      // Same code the RPC raises, mapped to a typed failure upstream.
      throw const PostgrestException(message: 'matjary:order_not_found');
    }

    final results = await Future.wait<Object?>([
      _client
          .from('order_items')
          .select(
            'product_name_ar, product_name_en, variant_label_ar, '
            'variant_label_en, unit_price, quantity, line_total, '
            'product_image_path',
          )
          .eq('order_id', orderId)
          .order('created_at', ascending: true),
      _client
          .from('payments')
          .select('provider, method, status, amount')
          .eq('order_id', orderId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle(),
      _client
          .from('delivery_tracking')
          .select('status, courier_name, courier_phone, estimated_delivery_at')
          .eq('order_id', orderId)
          .maybeSingle(),
      _client
          .from('profiles')
          .select('full_name, phone')
          .eq('id', order['user_id'] as String)
          .maybeSingle(),
    ]);

    final itemRows = results[0] as List<Map<String, dynamic>>;
    final profile = results[3] as Map<String, dynamic>?;
    return orderDetailsFromMaps(
      order: order,
      items: [
        for (final row in itemRows)
          orderItemFromMap(row, imageUrlFor: _imageUrlFor),
      ],
      customerName: profile?['full_name'] as String?,
      customerPhone: profile?['phone'] as String?,
      payment: orderPaymentFromMap(results[1] as Map<String, dynamic>?),
      tracking: orderTrackingFromMap(results[2] as Map<String, dynamic>?),
    );
  }

  Future<OrderStatus> updateOrderStatus(
    String orderId,
    OrderStatus newStatus,
  ) async {
    final result = await _client.rpc(
      'admin_update_order_status',
      params: {'p_order_id': orderId, 'p_new_status': newStatus.name},
    );
    return OrderStatus.fromString(result as String?);
  }
}
