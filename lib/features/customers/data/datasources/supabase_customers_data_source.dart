import 'package:matjary_admin/features/customers/data/models/customer_models.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/orders/data/models/order_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Customer reads through the S1 admin read policies on profiles /
/// addresses / orders. Read-only: this data source has no write path
/// at all, and the client holds no grant that could write another
/// customer's rows anyway.
///
/// Email is not fetched because it does not exist here: `profiles`
/// has no email column and `auth.users` is not client-readable. The
/// dashboard shows name / phone / registration date instead of
/// inventing a source.
class SupabaseCustomersDataSource {
  SupabaseCustomersDataSource(this._client);

  final SupabaseClient _client;

  /// Demo-scale caps, like the orders list's latest 200: far above
  /// the store's real volume, and stated in the README limits.
  static const int _customersLimit = 500;
  static const int _ordersLimit = 1000;
  static const int _customerOrdersLimit = 200;

  static const String _profileColumns =
      'id, full_name, phone, avatar_url, created_at';

  Future<List<AdminCustomer>> fetchCustomers() async {
    final profileRows = await _client
        .from('profiles')
        .select(_profileColumns)
        // Admins are not customers; the admin account stays out of
        // the list and its stats.
        .eq('is_admin', false)
        .order('created_at', ascending: false)
        .limit(_customersLimit);
    final customers = [for (final row in profileRows) customerFromMap(row)];
    if (customers.isEmpty) return customers;
    final orderRows = await _client
        .from('orders')
        .select('user_id, status, total, placed_at')
        .inFilter('user_id', [for (final customer in customers) customer.id])
        .order('placed_at', ascending: false)
        .limit(_ordersLimit);
    return aggregateCustomers(customers, [
      for (final row in orderRows) customerOrderRecordFromMap(row),
    ]);
  }

  Future<AdminCustomerDetails> fetchCustomerDetails(String customerId) async {
    final profile = await _client
        .from('profiles')
        .select('$_profileColumns, is_admin')
        .eq('id', customerId)
        .maybeSingle();
    if (profile == null || profile['is_admin'] == true) {
      throw const PostgrestException(message: 'matjary:customer_not_found');
    }

    final results = await Future.wait<Object?>([
      _client
          .from('addresses')
          .select(
            'id, label, recipient_name, phone, governorate_code, city, '
            'street, building, floor, apartment, notes, is_default, '
            'created_at',
          )
          .eq('user_id', customerId)
          .order('is_default', ascending: false)
          .order('created_at', ascending: false),
      _client
          .from('orders')
          .select(
            'id, user_id, status, payment_method, total, placed_at, '
            'order_items(quantity)',
          )
          .eq('user_id', customerId)
          .order('placed_at', ascending: false)
          .limit(_customerOrdersLimit),
      // Addresses store only the governorate code; names live here.
      _client
          .from('shipping_rates')
          .select('governorate_code, name_ar, name_en'),
    ]);

    final addressRows = results[0] as List<Map<String, dynamic>>;
    final orderRows = results[1] as List<Map<String, dynamic>>;
    final rateRows = results[2] as List<Map<String, dynamic>>;
    final governorates = <String, ({String ar, String en})>{
      for (final row in rateRows)
        row['governorate_code'] as String: (
          ar: row['name_ar'] as String? ?? '',
          en: row['name_en'] as String? ?? '',
        ),
    };

    final customer = aggregateCustomers(
      [customerFromMap(profile)],
      [for (final row in orderRows) customerOrderRecordFromMap(row)],
    ).single;

    return AdminCustomerDetails(
      customer: customer,
      addresses: [
        for (final row in addressRows)
          customerAddressFromMap(row, governorates: governorates),
      ],
      orders: [
        for (final row in orderRows)
          orderSummaryFromMap(row, customerName: customer.name),
      ],
    );
  }
}
