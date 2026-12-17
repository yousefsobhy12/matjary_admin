import 'package:equatable/equatable.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

export 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart'
    show OrderStatus;

/// How the customer pays, mirroring the `payment_method` enum.
enum OrderPaymentMethod {
  cashOnDelivery,
  card,
  wallet;

  static OrderPaymentMethod fromString(String? value) {
    return switch (value) {
      'card' => OrderPaymentMethod.card,
      'wallet' => OrderPaymentMethod.wallet,
      _ => OrderPaymentMethod.cashOnDelivery,
    };
  }

  bool get isOnline => this != OrderPaymentMethod.cashOnDelivery;
}

/// Latest payment attempt state, mirroring the `payment_status` enum.
enum OrderPaymentStatus {
  pending,
  paid,
  failed,
  refunded,
  cancelled;

  static OrderPaymentStatus? fromString(String? value) {
    return switch (value) {
      'pending' => OrderPaymentStatus.pending,
      'paid' => OrderPaymentStatus.paid,
      'failed' => OrderPaymentStatus.failed,
      'refunded' => OrderPaymentStatus.refunded,
      'cancelled' => OrderPaymentStatus.cancelled,
      _ => null,
    };
  }
}

/// Courier state, mirroring the `delivery_status` enum.
enum DeliveryStatus {
  pending,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  static DeliveryStatus? fromString(String? value) {
    return switch (value) {
      'pending' => DeliveryStatus.pending,
      'preparing' => DeliveryStatus.preparing,
      'on_the_way' => DeliveryStatus.onTheWay,
      'delivered' => DeliveryStatus.delivered,
      'cancelled' => DeliveryStatus.cancelled,
      _ => null,
    };
  }
}

/// Legal order transitions, mirroring the server-side guard in
/// `admin_update_order_status` (S3 migration). The UI only offers
/// these; the RPC re-checks them, so this is convenience, not the
/// security boundary.
extension OrderTransitions on OrderStatus {
  /// The single forward step, or null for terminal states.
  OrderStatus? get nextStatus => switch (this) {
    OrderStatus.pending => OrderStatus.confirmed,
    OrderStatus.confirmed => OrderStatus.preparing,
    OrderStatus.preparing => OrderStatus.shipped,
    OrderStatus.shipped => OrderStatus.delivered,
    OrderStatus.delivered || OrderStatus.cancelled => null,
  };

  /// Admin cancel is allowed until the order leaves the store.
  bool get canCancel => switch (this) {
    OrderStatus.pending ||
    OrderStatus.confirmed ||
    OrderStatus.preparing => true,
    OrderStatus.shipped ||
    OrderStatus.delivered ||
    OrderStatus.cancelled => false,
  };

  bool get isTerminal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;
}

/// Short human order reference: first 8 uuid chars, upper-cased, the
/// same reference the customer app shows.
String shortOrderId(String id) {
  final compact = id.replaceAll('-', '');
  final head = compact.length > 8 ? compact.substring(0, 8) : compact;
  return '#${head.toUpperCase()}';
}

/// One row of the orders list.
class AdminOrderSummary extends Equatable {
  const AdminOrderSummary({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.total,
    required this.placedAt,
    required this.itemCount,
    this.customerName,
  });

  final String id;
  final OrderStatus status;
  final OrderPaymentMethod paymentMethod;

  /// Payable total in EGP, shipping included.
  final double total;
  final DateTime placedAt;

  /// Total units across the order's lines.
  final int itemCount;
  final String? customerName;

  String get shortId => shortOrderId(id);

  @override
  List<Object?> get props => [
    id,
    status,
    paymentMethod,
    total,
    placedAt,
    itemCount,
    customerName,
  ];
}

/// Client-side filter + search over the fetched orders (the list is
/// capped at the latest 200, so this stays instant and the dashboard
/// needs no extra queries per keystroke). Search matches the
/// customer name or the order reference, short or full uuid, with
/// or without the leading '#'.
List<AdminOrderSummary> filterOrders(
  List<AdminOrderSummary> orders, {
  OrderStatus? status,
  String query = '',
}) {
  final normalized = query.trim().toLowerCase().replaceFirst('#', '');
  return [
    for (final order in orders)
      if ((status == null || order.status == status) &&
          (normalized.isEmpty ||
              (order.customerName ?? '').toLowerCase().contains(normalized) ||
              order.id.toLowerCase().contains(normalized) ||
              order.shortId.toLowerCase().contains(normalized)))
        order,
  ];
}

/// One purchased line, from the order-time snapshot (name/price/image
/// as they were when the order was placed).
class OrderItemLine extends Equatable {
  const OrderItemLine({
    required this.nameAr,
    required this.nameEn,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    this.variantAr,
    this.variantEn,
    this.imageUrl,
  });

  final String nameAr;
  final String nameEn;
  final String? variantAr;
  final String? variantEn;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final String? imageUrl;

  String nameFor(String languageCode) =>
      languageCode == 'ar' && nameAr.isNotEmpty ? nameAr : nameEn;

  String? variantFor(String languageCode) {
    final variant = languageCode == 'ar' ? variantAr : variantEn;
    return (variant == null || variant.isEmpty) ? null : variant;
  }

  @override
  List<Object?> get props => [
    nameAr,
    nameEn,
    variantAr,
    variantEn,
    unitPrice,
    quantity,
    lineTotal,
    imageUrl,
  ];
}

/// Shipping address as snapshotted onto the order at checkout.
class ShippingAddressSnapshot extends Equatable {
  const ShippingAddressSnapshot({
    this.recipientName,
    this.phone,
    this.governorateAr,
    this.governorateEn,
    this.city,
    this.street,
    this.building,
    this.floor,
    this.apartment,
    this.label,
    this.notes,
  });

  final String? recipientName;
  final String? phone;
  final String? governorateAr;
  final String? governorateEn;
  final String? city;
  final String? street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? label;
  final String? notes;

  String? governorateFor(String languageCode) =>
      languageCode == 'ar' ? governorateAr : governorateEn;

  @override
  List<Object?> get props => [
    recipientName,
    phone,
    governorateAr,
    governorateEn,
    city,
    street,
    building,
    floor,
    apartment,
    label,
    notes,
  ];
}

/// The latest payment attempt for an order.
class OrderPayment extends Equatable {
  const OrderPayment({
    required this.method,
    required this.status,
    required this.amount,
    this.provider,
  });

  final OrderPaymentMethod method;
  final OrderPaymentStatus status;
  final double amount;
  final String? provider;

  @override
  List<Object?> get props => [method, status, amount, provider];
}

/// Courier tracking state synced by the admin status RPC.
class OrderTracking extends Equatable {
  const OrderTracking({
    required this.status,
    this.courierName,
    this.courierPhone,
    this.estimatedDeliveryAt,
  });

  final DeliveryStatus status;
  final String? courierName;
  final String? courierPhone;
  final DateTime? estimatedDeliveryAt;

  @override
  List<Object?> get props => [
    status,
    courierName,
    courierPhone,
    estimatedDeliveryAt,
  ];
}

/// Everything the order details page renders.
class AdminOrderDetails extends Equatable {
  const AdminOrderDetails({
    required this.id,
    required this.status,
    required this.paymentMethod,
    required this.subtotal,
    required this.discountAmount,
    required this.shippingFee,
    required this.total,
    required this.placedAt,
    required this.address,
    required this.items,
    this.customerName,
    this.customerPhone,
    this.promoCode,
    this.notes,
    this.payment,
    this.tracking,
  });

  final String id;
  final OrderStatus status;
  final OrderPaymentMethod paymentMethod;
  final double subtotal;
  final double discountAmount;
  final double shippingFee;
  final double total;
  final DateTime placedAt;
  final ShippingAddressSnapshot address;
  final List<OrderItemLine> items;
  final String? customerName;
  final String? customerPhone;
  final String? promoCode;
  final String? notes;
  final OrderPayment? payment;
  final OrderTracking? tracking;

  String get shortId => shortOrderId(id);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// A pending online order with no paid payment: the store must not
  /// confirm it by hand, confirmation comes from the payment webhook
  /// (the RPC refuses with `matjary:order_not_paid`).
  bool get isAwaitingPayment =>
      status == OrderStatus.pending &&
      paymentMethod.isOnline &&
      payment?.status != OrderPaymentStatus.paid;

  @override
  List<Object?> get props => [
    id,
    status,
    paymentMethod,
    subtotal,
    discountAmount,
    shippingFee,
    total,
    placedAt,
    address,
    items,
    customerName,
    customerPhone,
    promoCode,
    notes,
    payment,
    tracking,
  ];
}
