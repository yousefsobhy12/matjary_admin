import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';

/// Row parsing for promo_codes. Numeric columns arrive as int,
/// double or String depending on the value, so everything goes
/// through [_toDouble] like the catalog models.

double _toDouble(Object? value) {
  return switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text) ?? 0,
    _ => 0,
  };
}

double? _toDoubleOrNull(Object? value) =>
    value == null ? null : _toDouble(value);

int _toInt(Object? value) {
  return switch (value) {
    final num number => number.toInt(),
    final String text => int.tryParse(text) ?? 0,
    _ => 0,
  };
}

int? _toIntOrNull(Object? value) => value == null ? null : _toInt(value);

DateTime? _toDateTimeOrNull(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}

AdminPromoCode promoCodeFromMap(Map<String, dynamic> row) {
  return AdminPromoCode(
    id: row['id'] as String,
    code: row['code'] as String? ?? '',
    discountType: DiscountType.fromDb(row['discount_type'] as String?),
    discountValue: _toDouble(row['discount_value']),
    minOrderAmount: _toDouble(row['min_order_amount']),
    maxDiscountAmount: _toDoubleOrNull(row['max_discount_amount']),
    startsAt: _toDateTimeOrNull(row['starts_at']),
    expiresAt: _toDateTimeOrNull(row['expires_at']),
    usageLimit: _toIntOrNull(row['usage_limit']),
    usedCount: _toInt(row['used_count']),
    isActive: row['is_active'] as bool? ?? true,
  );
}

/// Only the columns the S5 grants allow writing; used_count and
/// the timestamps are server-owned and never sent.
Map<String, dynamic> promoDraftToMap(PromoCodeDraft draft) {
  return {
    'code': draft.code,
    'discount_type': draft.discountType.dbValue,
    'discount_value': draft.discountValue,
    'min_order_amount': draft.minOrderAmount,
    'max_discount_amount': draft.maxDiscountAmount,
    'starts_at': draft.startsAt?.toUtc().toIso8601String(),
    'expires_at': draft.expiresAt?.toUtc().toIso8601String(),
    'usage_limit': draft.usageLimit,
    'is_active': draft.isActive,
  };
}
