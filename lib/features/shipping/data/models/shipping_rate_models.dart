import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';

/// Row parsing for shipping_rates. Numeric columns arrive as int,
/// double or String depending on the value, so everything goes
/// through [_toDouble] like the catalog models.

double _toDouble(Object? value) {
  return switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text) ?? 0,
    _ => 0,
  };
}

int _toInt(Object? value) {
  return switch (value) {
    final num number => number.toInt(),
    final String text => int.tryParse(text) ?? 0,
    _ => 0,
  };
}

AdminShippingRate shippingRateFromMap(Map<String, dynamic> row) {
  return AdminShippingRate(
    governorateCode: row['governorate_code'] as String? ?? '',
    nameAr: row['name_ar'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    fee: _toDouble(row['fee']),
    minDeliveryDays: _toInt(row['min_delivery_days']),
    maxDeliveryDays: _toInt(row['max_delivery_days']),
    isActive: row['is_active'] as bool? ?? true,
  );
}

/// Only the columns the S5 grant allows writing; governorate
/// names/codes are fixed and never sent.
Map<String, dynamic> shippingDraftToMap(ShippingRateDraft draft) {
  return {
    'fee': draft.fee,
    'min_delivery_days': draft.minDeliveryDays,
    'max_delivery_days': draft.maxDeliveryDays,
    'is_active': draft.isActive,
  };
}
