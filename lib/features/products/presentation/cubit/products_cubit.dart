import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit({required this._getProducts, required this._repository})
    : super(const ProductsState());

  final GetProducts _getProducts;
  final ProductsRepository _repository;

  Future<void> load() async {
    if (state.status != ProductsStatus.loaded) {
      emit(state.copyWith(status: ProductsStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getProducts();
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == ProductsStatus.loaded
              ? ProductsStatus.loaded
              : ProductsStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (catalog) => emit(
        state.copyWith(
          status: ProductsStatus.loaded,
          products: catalog.products,
          categories: catalog.categories,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  void setCategoryFilter(String? categoryId) {
    emit(
      categoryId == null
          ? state.copyWith(clearCategoryFilter: true)
          : state.copyWith(categoryFilter: categoryId),
    );
  }

  void setStatusFilter(ProductStatusFilter status) {
    emit(state.copyWith(statusFilter: status));
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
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
      (_) => emit(
        state.copyWith(
          products: [
            for (final item in state.products)
              if (item.id == product.id)
                item.copyWith(isActive: next)
              else
                item,
          ],
          lastAction: next
              ? ProductsAction.activated
              : ProductsAction.deactivated,
          actionCounter: state.actionCounter + 1,
          clearBusyProductId: true,
        ),
      ),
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
          lastAction: orphanPaths.isEmpty
              ? ProductsAction.deleted
              : ProductsAction.deletedWithOrphanFiles,
          actionCounter: state.actionCounter + 1,
          clearBusyProductId: true,
        ),
      ),
    );
  }
}
