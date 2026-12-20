import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/overview/data/models/overview_models.dart'
    show parseAmount;

String? _asStringOrNull(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

/// A profiles row before order aggregation (counts start at zero and
/// [aggregateCustomers] folds the orders in).
AdminCustomer customerFromMap(Map<String, dynamic> row) {
  return AdminCustomer(
    id: row['id'] as String,
    name: _asStringOrNull(row['full_name']),
    phone: _asStringOrNull(row['phone']),
    avatarUrl: _asStringOrNull(row['avatar_url']),
    registeredAt: DateTime.parse(row['created_at'] as String).toLocal(),
    orderCount: 0,
    totalSpend: 0,
  );
}

CustomerOrderRecord customerOrderRecordFromMap(Map<String, dynamic> row) {
  return CustomerOrderRecord(
    userId: row['user_id'] as String,
    status: OrderStatus.fromString(row['status'] as String?),
    total: parseAmount(row['total']),
    placedAt: DateTime.parse(row['placed_at'] as String).toLocal(),
  );
}

/// An addresses row; governorate display names come from the
/// shipping_rates lookup, keyed by code.
CustomerAddress customerAddressFromMap(
  Map<String, dynamic> row, {
  Map<String, ({String ar, String en})> governorates = const {},
}) {
  final code = row['governorate_code'] as String? ?? '';
  final names = governorates[code];
  return CustomerAddress(
    id: row['id'] as String,
    label: _asStringOrNull(row['label']),
    recipientName: row['recipient_name'] as String? ?? '',
    phone: row['phone'] as String? ?? '',
    governorateCode: code,
    governorateAr: names?.ar,
    governorateEn: names?.en,
    city: row['city'] as String? ?? '',
    street: row['street'] as String? ?? '',
    building: _asStringOrNull(row['building']),
    floor: _asStringOrNull(row['floor']),
    apartment: _asStringOrNull(row['apartment']),
    notes: _asStringOrNull(row['notes']),
    isDefault: row['is_default'] as bool? ?? false,
  );
}
