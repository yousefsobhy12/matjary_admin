import 'package:equatable/equatable.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';

/// One customer row in the read-only customers section.
///
/// Admin accounts are excluded by the query itself: this section is
/// for store customers, and the admin already sees their own account
/// in the shell. There is deliberately no email field -- `profiles`
/// has no email column and the auth email is not client-readable, so
/// the dashboard shows only what the profile actually holds.
class AdminCustomer extends Equatable {
  const AdminCustomer({
    required this.id,
    required this.registeredAt,
    required this.orderCount,
    required this.totalSpend,
    this.name,
    this.phone,
    this.avatarUrl,
    this.lastOrderAt,
  });

  final String id;
  final String? name;
  final String? phone;
  final String? avatarUrl;

  /// Profile creation time (registration), local time.
  final DateTime registeredAt;

  /// Every order the customer placed, cancelled ones included.
  final int orderCount;

  /// Sum of order totals in EGP, cancelled orders excluded -- a
  /// cancelled order was never paid for or delivered, so counting it
  /// would inflate the customer's value to the store.
  final double totalSpend;

  final DateTime? lastOrderAt;

  AdminCustomer copyWith({
    int? orderCount,
    double? totalSpend,
    DateTime? lastOrderAt,
  }) {
    return AdminCustomer(
      id: id,
      name: name,
      phone: phone,
      avatarUrl: avatarUrl,
      registeredAt: registeredAt,
      orderCount: orderCount ?? this.orderCount,
      totalSpend: totalSpend ?? this.totalSpend,
      lastOrderAt: lastOrderAt ?? this.lastOrderAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    avatarUrl,
    registeredAt,
    orderCount,
    totalSpend,
    lastOrderAt,
  ];
}

/// The order fields the customer aggregation needs, reduced from an
/// orders row so the aggregation stays pure and unit-testable.
class CustomerOrderRecord extends Equatable {
  const CustomerOrderRecord({
    required this.userId,
    required this.status,
    required this.total,
    required this.placedAt,
  });

  final String userId;
  final OrderStatus status;
  final double total;
  final DateTime placedAt;

  @override
  List<Object?> get props => [userId, status, total, placedAt];
}

/// Folds [orders] into each customer's count / spend / last order.
/// Order count includes cancelled orders; spend excludes them (see
/// [AdminCustomer.totalSpend]). Customers keep their input order
/// (newest registered first from the query).
List<AdminCustomer> aggregateCustomers(
  List<AdminCustomer> customers,
  List<CustomerOrderRecord> orders,
) {
  final byUser = <String, List<CustomerOrderRecord>>{};
  for (final order in orders) {
    byUser.putIfAbsent(order.userId, () => []).add(order);
  }
  return [
    for (final customer in customers)
      () {
        final own = byUser[customer.id] ?? const <CustomerOrderRecord>[];
        var spend = 0.0;
        DateTime? last;
        for (final order in own) {
          if (order.status != OrderStatus.cancelled) spend += order.total;
          if (last == null || order.placedAt.isAfter(last)) {
            last = order.placedAt;
          }
        }
        return customer.copyWith(
          orderCount: own.length,
          totalSpend: spend,
          lastOrderAt: last,
        );
      }(),
  ];
}

/// Client-side search over the fetched customers. Matches the name
/// with the same Arabic normalization as product search (letter
/// variants and Arabic-Indic digits), and the phone by its digits,
/// so `٠١٠٠` and `0100` find the same customer. An empty query (or
/// one below the two-character minimum, filtered out by the cubit)
/// returns everyone.
List<AdminCustomer> filterCustomers(
  List<AdminCustomer> customers,
  String query,
) {
  final term = normalizeSearchText(query.trim());
  if (term.isEmpty) return customers;
  final digits = term.replaceAll(RegExp(r'\D'), '');
  return [
    for (final customer in customers)
      if (normalizeSearchText(customer.name ?? '').contains(term) ||
          (digits.isNotEmpty &&
              (customer.phone ?? '')
                  .replaceAll(RegExp(r'\D'), '')
                  .contains(digits)))
        customer,
  ];
}

/// One saved address from the customer's address book.
class CustomerAddress extends Equatable {
  const CustomerAddress({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.governorateCode,
    required this.city,
    required this.street,
    required this.isDefault,
    this.label,
    this.governorateAr,
    this.governorateEn,
    this.building,
    this.floor,
    this.apartment,
    this.notes,
  });

  final String id;
  final String? label;
  final String recipientName;
  final String phone;

  /// The stored code, plus the display names looked up from
  /// `shipping_rates` (addresses store only the code).
  final String governorateCode;
  final String? governorateAr;
  final String? governorateEn;
  final String city;
  final String street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? notes;
  final bool isDefault;

  String governorateFor(String languageCode) {
    final name = languageCode == 'ar' ? governorateAr : governorateEn;
    return (name == null || name.isEmpty) ? governorateCode : name;
  }

  @override
  List<Object?> get props => [
    id,
    label,
    recipientName,
    phone,
    governorateCode,
    governorateAr,
    governorateEn,
    city,
    street,
    building,
    floor,
    apartment,
    notes,
    isDefault,
  ];
}

/// Everything the customer details page renders.
class AdminCustomerDetails extends Equatable {
  const AdminCustomerDetails({
    required this.customer,
    required this.addresses,
    required this.orders,
  });

  final AdminCustomer customer;

  /// Default address first, then newest.
  final List<CustomerAddress> addresses;

  /// Newest first; each row links to the order details page.
  final List<AdminOrderSummary> orders;

  @override
  List<Object?> get props => [customer, addresses, orders];
}
