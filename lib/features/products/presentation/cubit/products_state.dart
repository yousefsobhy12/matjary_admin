import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';

enum ProductsStatus { loading, loaded, failure }

/// One-off outcomes the list page announces with a snackbar.
enum ProductsAction { activated, deactivated, deleted, deletedWithOrphanFiles }

class ProductsState extends Equatable {
  const ProductsState({
    this.status = ProductsStatus.loading,
    this.products = const [],
    this.categories = const [],
    this.categoryFilter,
    this.statusFilter = ProductStatusFilter.all,
    this.query = '',
    this.failure,
    this.actionFailure,
    this.lastAction,
    this.actionCounter = 0,
    this.isRefreshing = false,
    this.busyProductId,
  });

  final ProductsStatus status;

  /// Every product, active and inactive, newest first;
  /// [visibleProducts] applies the filters on top.
  final List<AdminProductSummary> products;
  final List<AdminCategory> categories;

  /// Null means "all categories".
  final String? categoryFilter;
  final ProductStatusFilter statusFilter;
  final String query;
  final Failure? failure;

  /// Failure of the last toggle/delete, shown as a snackbar.
  final Failure? actionFailure;
  final ProductsAction? lastAction;

  /// Bumped on every action outcome so identical consecutive
  /// outcomes still announce.
  final int actionCounter;
  final bool isRefreshing;

  /// Product with a toggle/delete in flight.
  final String? busyProductId;

  List<AdminProductSummary> get visibleProducts => filterProducts(
    products,
    categoryId: categoryFilter,
    status: statusFilter,
    query: query,
  );

  int countFor(ProductStatusFilter status) => switch (status) {
    ProductStatusFilter.all => products.length,
    ProductStatusFilter.active =>
      products.where((product) => product.isActive).length,
    ProductStatusFilter.inactive =>
      products.where((product) => !product.isActive).length,
  };

  String? categoryName(String categoryId, String languageCode) {
    for (final category in categories) {
      if (category.id == categoryId) return category.nameFor(languageCode);
    }
    return null;
  }

  ProductsState copyWith({
    ProductsStatus? status,
    List<AdminProductSummary>? products,
    List<AdminCategory>? categories,
    String? categoryFilter,
    bool clearCategoryFilter = false,
    ProductStatusFilter? statusFilter,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    ProductsAction? lastAction,
    bool clearLastAction = false,
    int? actionCounter,
    bool? isRefreshing,
    String? busyProductId,
    bool clearBusyProductId = false,
  }) {
    return ProductsState(
      status: status ?? this.status,
      products: products ?? this.products,
      categories: categories ?? this.categories,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      statusFilter: statusFilter ?? this.statusFilter,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      lastAction: clearLastAction ? null : (lastAction ?? this.lastAction),
      actionCounter: actionCounter ?? this.actionCounter,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      busyProductId: clearBusyProductId
          ? null
          : (busyProductId ?? this.busyProductId),
    );
  }

  @override
  List<Object?> get props => [
    status,
    products,
    categories,
    categoryFilter,
    statusFilter,
    query,
    failure,
    actionFailure,
    lastAction,
    actionCounter,
    isRefreshing,
    busyProductId,
  ];
}
