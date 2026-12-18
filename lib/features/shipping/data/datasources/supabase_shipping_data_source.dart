import 'package:matjary_admin/features/shipping/data/models/shipping_rate_models.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shipping-rate reads/writes through the S5 admin policies. The
/// admin read policy exposes inactive governorates too (customers
/// still see active rates only through the untouched public-read
/// policy), and the column-level update grant limits writes to
/// fee / delivery window / active.
class SupabaseShippingDataSource {
  SupabaseShippingDataSource(this._client);

  final SupabaseClient _client;

  static const String _columns =
      'governorate_code, name_ar, name_en, fee, min_delivery_days, '
      'max_delivery_days, is_active';

  /// Cheapest first, name as the tiebreak so equal fees keep a
  /// stable order between loads.
  Future<List<AdminShippingRate>> fetchShippingRates() async {
    final rows = await _client
        .from('shipping_rates')
        .select(_columns)
        .order('fee', ascending: true)
        .order('name_en', ascending: true);
    return [for (final row in rows) shippingRateFromMap(row)];
  }

  Future<AdminShippingRate> updateShippingRate(
    String governorateCode,
    ShippingRateDraft draft,
  ) async {
    final row = await _client
        .from('shipping_rates')
        .update(shippingDraftToMap(draft))
        .eq('governorate_code', governorateCode)
        .select(_columns)
        .single();
    return shippingRateFromMap(row);
  }
}
