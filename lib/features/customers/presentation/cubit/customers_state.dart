import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';

enum CustomersStatus { loading, loaded, failure }

class CustomersState extends Equatable {
  const CustomersState({
    this.status = CustomersStatus.loading,
    this.customers = const [],
    this.query = '',
    this.appliedQuery = '',
    this.failure,
    this.isRefreshing = false,
  });

  final CustomersStatus status;

  /// Every customer, newest registered first. Search runs
  /// client-side over the fetched list.
  final List<AdminCustomer> customers;

  /// What the admin typed; [appliedQuery] is what actually filters,
  /// after the debounce and the two-character minimum.
  final String query;
  final String appliedQuery;
  final Failure? failure;
  final bool isRefreshing;

  bool get searchTooShort =>
      query.trim().isNotEmpty && !isProductSearchActive(query);

  List<AdminCustomer> get visibleCustomers =>
      filterCustomers(customers, appliedQuery);

  int get totalOrders =>
      customers.fold(0, (sum, customer) => sum + customer.orderCount);

  double get totalSpend =>
      customers.fold(0.0, (sum, customer) => sum + customer.totalSpend);

  CustomersState copyWith({
    CustomersStatus? status,
    List<AdminCustomer>? customers,
    String? query,
    String? appliedQuery,
    Failure? failure,
    bool clearFailure = false,
    bool? isRefreshing,
  }) {
    return CustomersState(
      status: status ?? this.status,
      customers: customers ?? this.customers,
      query: query ?? this.query,
      appliedQuery: appliedQuery ?? this.appliedQuery,
      failure: clearFailure ? null : (failure ?? this.failure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    status,
    customers,
    query,
    appliedQuery,
    failure,
    isRefreshing,
  ];
}
