import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_state.dart';

/// Products list with server-side lazy loading: one page at a
/// time, infinite scroll for the next, and search/category/status
/// applied in Postgres. Search mirrors the customer app (same
/// normalization, 400ms debounce) and only starts at two typed
/// characters; below that the unfiltered list shows.
class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required this._getProducts, required this._repository})
    : super(const ProductsState());

  final GetProducts _getProducts;
  final ProductsRepository _repository;

  Timer? _searchDebounce;

  /// Bumped whenever the query changes or a refresh starts, so a
  /// slow page response for an old filter/search can never
  /// overwrite the newer list.
  int _generation = 0;

  ProductsQuery _query({int page = 0}) => ProductsQuery(
    page: page,
    categoryId: state.categoryFilter,
    status: state.statusFilter,
    // Below two characters there is no search filter at all.
    searchText: isProductSearchActive(state.query) ? state.query : '',
  );

  /// First load (or full refresh): categories + first page.
  Future<void> load() async {
    final generation = ++_generation;
    if (state.status != ProductsStatus.loaded) {
      emit(state.copyWith(status: ProductsStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final categoriesResult = await _repository.getCategories();
    if (generation != _generation || isClosed) return;
    final categories = categoriesResult.fold(
      (_) => state.categories,
      (categories) => categories,
    );
    final result = await _getProducts(_query());
    if (generation != _generation || isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == ProductsStatus.loaded
              ? ProductsStatus.loaded
              : ProductsStatus.failure,
          categories: categories,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: ProductsStatus.loaded,
          products: page.products,
          categories: categories,
          counts: page.counts,
          totalCount: page.totalCount,
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
          clearLoadMoreFailure: true,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  /// Next page, appended. Called by the page near the bottom.
  Future<void> loadMore() async {
    if (state.status != ProductsStatus.loaded ||
        state.isLoadingMore ||
        state.isRefreshing ||
        !state.hasMore) {
      return;
    }
    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final result = await _getProducts(_query(page: state.page + 1));
    if (generation != _generation || isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoadingMore: false, loadMoreFailure: failure)),
      (page) {
        // Defensive de-dupe: a row created between page fetches
        // shifts the window, and showing it twice helps nobody.
        final seen = {for (final product in state.products) product.id};
        emit(
          state.copyWith(
            products: [
              ...state.products,
              for (final product in page.products)
                if (!seen.contains(product.id)) product,
            ],
            counts: page.counts,
            totalCount: page.totalCount,
            page: page.page,
            hasMore: page.hasMore,
            isLoadingMore: false,
            clearLoadMoreFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _reloadFirstPage() async {
    final generation = ++_generation;
    emit(
      state.copyWith(
        isRefreshing: state.status == ProductsStatus.loaded,
        status: state.status == ProductsStatus.loaded
            ? ProductsStatus.loaded
            : ProductsStatus.loading,
        isLoadingMore: false,
        clearLoadMoreFailure: true,
        clearFailure: true,
      ),
    );
    final result = await _getProducts(_query());
    if (generation != _generation || isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: state.products.isEmpty
              ? ProductsStatus.failure
              : ProductsStatus.loaded,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: ProductsStatus.loaded,
          products: page.products,
          counts: page.counts,
          totalCount: page.totalCount,
          page: page.page,
          hasMore: page.hasMore,
          isRefreshing: false,
          clearFailure: true,
        ),
      ),
    );
  }

  void setCategoryFilter(String? categoryId) {
    if (categoryId == state.categoryFilter) return;
    emit(
      categoryId == null
          ? state.copyWith(clearCategoryFilter: true)
          : state.copyWith(categoryFilter: categoryId),
    );
    unawaited(_reloadFirstPage());
  }

  void setStatusFilter(ProductStatusFilter status) {
    if (status == state.statusFilter) return;
    emit(state.copyWith(statusFilter: status));
    unawaited(_reloadFirstPage());
  }

  /// Debounced like the customer app: one request for the finished
  /// word. A single character never searches; dropping back below
  /// two characters clears the search filter again.
  void setQuery(String query) {
    final wasActive = isProductSearchActive(state.query);
    emit(state.copyWith(query: query));
    _searchDebounce?.cancel();
    if (!isProductSearchActive(query)) {
      // No search below two characters. Only reload when a search
      // was actually applied before, so typing the first letter
      // does not refetch the same unfiltered list.
      if (wasActive) unawaited(_reloadFirstPage());
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!isClosed) unawaited(_reloadFirstPage());
    });
  }

  Future<void> toggleActive(AdminProductSummary product) async {
    if (state.busyProductId != null) return;
    final next = !product.isActive;
    emit(
      state.copyWith(
        busyProductId: product.id,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.setProductActive(product.id, next);
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
          clearBusyProductId: true,
        ),
      ),
      (_) {
        // Update in place + chip counts. If a status filter is on,
        // the row no longer belongs to this list, so it leaves and
        // the total drops; the next page fetch backfills on scroll.
        final leavesList =
            state.statusFilter != ProductStatusFilter.all &&
            ((state.statusFilter == ProductStatusFilter.active) != next);
        emit(
          state.copyWith(
            products: [
              for (final item in state.products)
                if (item.id == product.id)
                  if (!leavesList) item.copyWith(isActive: next) else item,
            ],
            counts: ProductStatusCounts(
              active: state.counts.active + (next ? 1 : -1),
              inactive: state.counts.inactive + (next ? -1 : 1),
            ),
            totalCount: leavesList ? state.totalCount - 1 : state.totalCount,
            hasMore: state.hasMore,
            lastAction: next
                ? ProductsAction.activated
                : ProductsAction.deactivated,
            actionCounter: state.actionCounter + 1,
            clearBusyProductId: true,
          ),
        );
      },
    );
  }

  Future<void> deleteProduct(AdminProductSummary product) async {
    if (state.busyProductId != null) return;
    emit(
      state.copyWith(
        busyProductId: product.id,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.deleteProduct(product.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
          clearBusyProductId: true,
        ),
      ),
      (orphanPaths) => emit(
        state.copyWith(
          products: [
            for (final item in state.products)
              if (item.id != product.id) item,
          ],
          counts: ProductStatusCounts(
            active: state.counts.active - (product.isActive ? 1 : 0),
            inactive: state.counts.inactive - (product.isActive ? 0 : 1),
          ),
          totalCount: state.totalCount - 1,
          lastAction: orphanPaths.isEmpty
              ? ProductsAction.deleted
              : ProductsAction.deletedWithOrphanFiles,
          actionCounter: state.actionCounter + 1,
          clearBusyProductId: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
