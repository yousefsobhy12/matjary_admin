import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';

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
    this.counts = const ProductStatusCounts(),
    this.totalCount = 0,
    this.page = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailure,
    this.failure,
    this.actionFailure,
    this.lastAction,
    this.actionCounter = 0,
    this.isRefreshing = false,
    this.busyProductId,
  });

  final ProductsStatus status;

  /// Pages loaded so far for the current filters, newest first.
  /// The server already applied search/category/status, so this is
  /// exactly what the list shows.
  final List<AdminProductSummary> products;
  final List<AdminCategory> categories;

  /// Null means "all categories".
  final String? categoryFilter;
  final ProductStatusFilter statusFilter;

  /// Raw typed search text. It only filters once it reaches
  /// [minProductSearchLength] characters.
  final String query;

  /// Status chip totals for the current search + category.
  final ProductStatusCounts counts;

  /// Rows matching the full current query on the server.
  final int totalCount;

  /// Last loaded page index (0-based).
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  /// A failed next page: the loaded rows stay, with a retry row.
  final Failure? loadMoreFailure;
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

  /// True while the typed text is a single character: no search
  /// runs yet, and the page shows the "type two characters" hint.
  bool get searchTooShort =>
      query.trim().isNotEmpty && !isProductSearchActive(query);

  int countFor(ProductStatusFilter status) => counts.countFor(status);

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
    ProductStatusCounts? counts,
    int? totalCount,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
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
      counts: counts ?? this.counts,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : (loadMoreFailure ?? this.loadMoreFailure),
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
    counts,
    totalCount,
    page,
    hasMore,
    isLoadingMore,
    loadMoreFailure,
    failure,
    actionFailure,
    lastAction,
    actionCounter,
    isRefreshing,
    busyProductId,
  ];
}
