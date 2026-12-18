import 'package:matjary_admin/features/offers/data/models/promo_code_models.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Promo-code reads/writes through the S5 admin policies. The
/// browser only holds the publishable key; every row below is
/// gated in Postgres by `is_admin()` policies (customers cannot
/// even read the table), column-level grants keep used_count
/// server-owned, and hard delete goes through the
/// `admin_delete_promo_code` RPC.
class SupabaseOffersDataSource {
  SupabaseOffersDataSource(this._client);

  final SupabaseClient _client;

  static const String _columns =
      'id, code, discount_type, discount_value, min_order_amount, '
      'max_discount_amount, starts_at, expires_at, usage_limit, '
      'used_count, is_active, created_at';

  Future<List<AdminPromoCode>> fetchPromoCodes() async {
    final rows = await _client
        .from('promo_codes')
        .select(_columns)
        .order('created_at', ascending: false)
        .order('id', ascending: false);
    return [for (final row in rows) promoCodeFromMap(row)];
  }

  Future<AdminPromoCode> createPromoCode(PromoCodeDraft draft) async {
    final row = await _client
        .from('promo_codes')
        .insert(promoDraftToMap(draft))
        .select(_columns)
        .single();
    return promoCodeFromMap(row);
  }

  Future<AdminPromoCode> updatePromoCode(
    String promoCodeId,
    PromoCodeDraft draft,
  ) async {
    final row = await _client
        .from('promo_codes')
        .update(promoDraftToMap(draft))
        .eq('id', promoCodeId)
        .select(_columns)
        .single();
    return promoCodeFromMap(row);
  }

  Future<void> setPromoCodeActive(String promoCodeId, bool isActive) async {
    await _client
        .from('promo_codes')
        .update({'is_active': isActive})
        .eq('id', promoCodeId);
  }

  Future<void> deletePromoCode(String promoCodeId) async {
    await _client.rpc(
      'admin_delete_promo_code',
      params: {'p_promo_code_id': promoCodeId},
    );
  }
}
