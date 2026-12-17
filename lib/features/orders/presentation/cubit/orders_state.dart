import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';

enum OrdersStatus { loading, loaded, failure }

class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.statusFilter,
    this.query = '',
    this.failure,
    this.isRefreshing = false,
  });

  final OrdersStatus status;

  /// Every fetched order (latest 200, newest first); [visibleOrders]
  /// applies the filter/search on top.
  final List<AdminOrderSummary> orders;

  /// Null means "all statuses".
  final OrderStatus? statusFilter;
  final String query;
  final Failure? failure;
  final bool isRefreshing;

  List<AdminOrderSummary> get visibleOrders =>
      filterOrders(orders, status: statusFilter, query: query);

  int countFor(OrderStatus? status) => status == null
      ? orders.length
      : orders.where((order) => order.status == status).length;

  OrdersState copyWith({
    OrdersStatus? status,
    List<AdminOrderSummary>? orders,
    OrderStatus? statusFilter,
    bool clearStatusFilter = false,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    bool? isRefreshing,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    status,
    orders,
    statusFilter,
    query,
    failure,
    isRefreshing,
  ];
}
