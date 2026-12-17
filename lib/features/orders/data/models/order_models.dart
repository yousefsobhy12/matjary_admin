import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/overview/data/models/overview_models.dart'
    show parseAmount;

String? _asStringOrNull(Object? value) {
  if (value is String && value.isNotEmpty) return value;
  return null;
}

AdminOrderSummary orderSummaryFromMap(
  Map<String, dynamic> row, {
  String? customerName,
}) {
  final items = row['order_items'];
  var itemCount = 0;
  if (items is List) {
    for (final item in items) {
      if (item is Map) {
        itemCount += (item['quantity'] as num?)?.toInt() ?? 0;
      }
    }
  }
  return AdminOrderSummary(
    id: row['id'] as String,
    status: OrderStatus.fromString(row['status'] as String?),
    paymentMethod: OrderPaymentMethod.fromString(
      row['payment_method'] as String?,
    ),
    total: parseAmount(row['total']),
    placedAt: DateTime.parse(row['placed_at'] as String).toLocal(),
    itemCount: itemCount,
    customerName: customerName,
  );
}

OrderItemLine orderItemFromMap(
  Map<String, dynamic> row, {
  required String? Function(String? path) imageUrlFor,
}) {
  return OrderItemLine(
    nameAr: row['product_name_ar'] as String? ?? '',
    nameEn: row['product_name_en'] as String? ?? '',
    variantAr: _asStringOrNull(row['variant_label_ar']),
    variantEn: _asStringOrNull(row['variant_label_en']),
    unitPrice: parseAmount(row['unit_price']),
    quantity: (row['quantity'] as num?)?.toInt() ?? 0,
    lineTotal: parseAmount(row['line_total']),
    imageUrl: imageUrlFor(_asStringOrNull(row['product_image_path'])),
  );
}

ShippingAddressSnapshot shippingAddressFromJson(Object? value) {
  final map = value is Map ? value : const <String, dynamic>{};
  return ShippingAddressSnapshot(
    recipientName: _asStringOrNull(map['recipient_name']),
    phone: _asStringOrNull(map['phone']),
    governorateAr: _asStringOrNull(map['governorate_name_ar']),
    governorateEn: _asStringOrNull(map['governorate_name_en']),
    city: _asStringOrNull(map['city']),
    street: _asStringOrNull(map['street']),
    building: _asStringOrNull(map['building']),
    floor: _asStringOrNull(map['floor']),
    apartment: _asStringOrNull(map['apartment']),
    label: _asStringOrNull(map['label']),
    notes: _asStringOrNull(map['notes']),
  );
}

OrderPayment? orderPaymentFromMap(Map<String, dynamic>? row) {
  if (row == null) return null;
  final status = OrderPaymentStatus.fromString(row['status'] as String?);
  if (status == null) return null;
  return OrderPayment(
    method: OrderPaymentMethod.fromString(row['method'] as String?),
    status: status,
    amount: parseAmount(row['amount']),
    provider: _asStringOrNull(row['provider']),
  );
}

OrderTracking? orderTrackingFromMap(Map<String, dynamic>? row) {
  if (row == null) return null;
  final status = DeliveryStatus.fromString(row['status'] as String?);
  if (status == null) return null;
  final eta = row['estimated_delivery_at'] as String?;
  return OrderTracking(
    status: status,
    courierName: _asStringOrNull(row['courier_name']),
    courierPhone: _asStringOrNull(row['courier_phone']),
    estimatedDeliveryAt: eta == null ? null : DateTime.tryParse(eta)?.toLocal(),
  );
}

AdminOrderDetails orderDetailsFromMaps({
  required Map<String, dynamic> order,
  required List<OrderItemLine> items,
  String? customerName,
  String? customerPhone,
  OrderPayment? payment,
  OrderTracking? tracking,
}) {
  return AdminOrderDetails(
    id: order['id'] as String,
    status: OrderStatus.fromString(order['status'] as String?),
    paymentMethod: OrderPaymentMethod.fromString(
      order['payment_method'] as String?,
    ),
    subtotal: parseAmount(order['subtotal']),
    discountAmount: parseAmount(order['discount_amount']),
    shippingFee: parseAmount(order['shipping_fee']),
    total: parseAmount(order['total']),
    placedAt: DateTime.parse(order['placed_at'] as String).toLocal(),
    address: shippingAddressFromJson(order['shipping_address']),
    items: items,
    customerName: customerName,
    customerPhone: customerPhone,
    promoCode: _asStringOrNull(order['promo_code']),
    notes: _asStringOrNull(order['notes']),
    payment: payment,
    tracking: tracking,
  );
}
