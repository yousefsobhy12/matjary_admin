import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_product_details.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_state.dart';

/// Editor for one product. A null [productId] means "new product":
/// only the form is available until the first save, after which the
/// page moves to the edit route and variants/images unlock.
class ProductEditorCubit extends Cubit<ProductEditorState> {
  ProductEditorCubit({
    required this.productId,
    required this._getProductDetails,
    required this._repository,
  }) : super(const ProductEditorState());

  final String? productId;
  final GetProductDetails _getProductDetails;
  final ProductsRepository _repository;

  Future<void> load() async {
    emit(
      state.copyWith(status: ProductEditorStatus.loading, clearFailure: true),
    );
    final id = productId;
    if (id == null) {
      final result = await _repository.getCategories();
      result.fold(
        (failure) => emit(
          state.copyWith(status: ProductEditorStatus.failure, failure: failure),
        ),
        (categories) => emit(
          state.copyWith(
            status: ProductEditorStatus.loaded,
            categories: categories,
            clearFailure: true,
          ),
        ),
      );
      return;
    }
    final result = await _getProductDetails(id);
    result.fold(
      (failure) => emit(
        state.copyWith(status: ProductEditorStatus.failure, failure: failure),
      ),
      (details) => emit(
        state.copyWith(
          status: ProductEditorStatus.loaded,
          details: details,
          categories: details.categories,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> saveProduct(ProductDraft draft) async {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        isSaving: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final existing = state.details?.product;
    final result = existing == null
        ? await _repository.createProduct(draft)
        : await _repository.updateProduct(existing.id, draft);
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          isSaving: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (product) async {
        if (existing == null) {
          // Page navigates to /products/<id>/edit, which reloads
          // everything (variants/images sections unlock there).
          emit(
            state.copyWith(
              isSaving: false,
              savedProductId: product.id,
              lastAction: ProductEditorAction.saved,
              actionCounter: state.actionCounter + 1,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            isSaving: false,
            details: AdminProductDetails(
              product: product,
              variants: state.details!.variants,
              images: state.details!.images,
              categories: state.details!.categories,
            ),
            lastAction: ProductEditorAction.saved,
            actionCounter: state.actionCounter + 1,
          ),
        );
      },
    );
  }

  Future<void> saveVariant(String? variantId, VariantDraft draft) async {
    final details = state.details;
    if (details == null || state.isBusy) return;
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.saveVariant(
      details.product.id,
      variantId,
      draft,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (variant) => emit(
        state.copyWith(
          isBusy: false,
          details: AdminProductDetails(
            product: details.product,
            variants: variantId == null
                ? [...details.variants, variant]
                : [
                    for (final item in details.variants)
                      if (item.id == variant.id) variant else item,
                  ],
            images: details.images,
            categories: details.categories,
          ),
          lastAction: ProductEditorAction.variantSaved,
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }

  Future<void> deleteVariant(ProductVariant variant) async {
    final details = state.details;
    if (details == null || state.isBusy) return;
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.deleteVariant(variant.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (_) => emit(
        state.copyWith(
          isBusy: false,
          details: AdminProductDetails(
            product: details.product,
            variants: [
              for (final item in details.variants)
                if (item.id != variant.id) item,
            ],
            images: details.images,
            categories: details.categories,
          ),
          lastAction: ProductEditorAction.variantDeleted,
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }

  Future<void> uploadImages(List<PickedProductImage> images) async {
    final details = state.details;
    if (details == null || state.isBusy || images.isEmpty) return;
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.uploadImages(details.product, images);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (refreshed) => emit(
        state.copyWith(
          isBusy: false,
          details: AdminProductDetails(
            product: details.product,
            variants: details.variants,
            images: refreshed,
            categories: details.categories,
          ),
          lastAction: ProductEditorAction.imagesUploaded,
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }

  Future<void> deleteImage(ProductImage image) async {
    final details = state.details;
    if (details == null || state.isBusy) return;
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.deleteImage(image);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (orphanPath) => emit(
        state.copyWith(
          isBusy: false,
          details: AdminProductDetails(
            product: details.product,
            variants: details.variants,
            images: [
              for (final item in details.images)
                if (item.id != image.id) item,
            ],
            categories: details.categories,
          ),
          lastAction: orphanPath == null
              ? ProductEditorAction.imageDeleted
              : ProductEditorAction.imageCleanupFailed,
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }

  /// Moves an image one step earlier/later in the gallery.
  Future<void> moveImage(ProductImage image, int direction) async {
    final details = state.details;
    if (details == null || state.isBusy) return;
    final images = [...details.images];
    final index = images.indexWhere((item) => item.id == image.id);
    final target = index + direction;
    if (index < 0 || target < 0 || target >= images.length) return;
    final moved = images.removeAt(index);
    images.insert(target, moved);
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.reorderImages(details.product.id, images);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (refreshed) => emit(
        state.copyWith(
          isBusy: false,
          details: AdminProductDetails(
            product: details.product,
            variants: details.variants,
            images: refreshed,
            categories: details.categories,
          ),
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }

  Future<void> deleteProduct() async {
    final details = state.details;
    if (details == null || state.isBusy) return;
    emit(
      state.copyWith(
        isBusy: true,
        clearActionFailure: true,
        clearLastAction: true,
      ),
    );
    final result = await _repository.deleteProduct(details.product.id);
    result.fold(
      (failure) => emit(
        state.copyWith(
          isBusy: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (orphanPaths) => emit(
        state.copyWith(
          isBusy: false,
          deleted: true,
          lastAction: orphanPaths.isEmpty
              ? ProductEditorAction.deleted
              : ProductEditorAction.deletedWithOrphanFiles,
          actionCounter: state.actionCounter + 1,
        ),
      ),
    );
  }
}
