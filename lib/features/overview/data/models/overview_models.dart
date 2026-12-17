import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

/// Postgres `numeric` columns arrive as `num` or `String` depending on
/// the value, so parse defensively instead of casting.
double parseAmount(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

OrderRecord orderRecordFromMap(Map<String, dynamic> row) {
  return OrderRecord(
    id: row['id'] as String,
    status: OrderStatus.fromString(row['status'] as String?),
    total: parseAmount(row['total']),
    placedAt: DateTime.parse(row['placed_at'] as String).toLocal(),
  );
}

LatestOrder latestOrderFromMap(
  Map<String, dynamic> row, {
  String? customerName,
}) {
  return LatestOrder(
    id: row['id'] as String,
    status: OrderStatus.fromString(row['status'] as String?),
    total: parseAmount(row['total']),
    placedAt: DateTime.parse(row['placed_at'] as String).toLocal(),
    customerName: customerName,
  );
}

LowStockProduct lowStockProductFromMap(Map<String, dynamic> row) {
  return LowStockProduct(
    id: row['id'] as String,
    nameAr: row['name_ar'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    stock: (row['stock'] as num?)?.toInt() ?? 0,
    price: parseAmount(row['price']),
  );
}
