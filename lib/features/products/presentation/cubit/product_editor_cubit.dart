import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_product_details.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_state.dart';

/// Editor for one product. A null [productId] means "new product":
/// the form and image picking are available from the start (picked
/// images upload right after the product is created), variants
/// unlock after the first save on the edit route.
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

  /// Saves the form. On create, [pendingImages] picked on the add
  /// page upload in order right after the product row exists; if
  /// that upload fails the product stays saved, the failure is
  /// flagged, and the page still moves to the edit route to retry
  /// there -- saving again can never create a duplicate.
  Future<void> saveProduct(
    ProductDraft draft, {
    List<PickedProductImage> pendingImages = const [],
  }) async {
    if (state.isSaving) return;
    emit(
      state.copyWith(
        isSaving: true,
        clearActionFailure: true,
        clearLastAction: true,
        imageUploadFailedAfterCreate: false,
      ),
    );
    final existing = state.details?.product;
    if (existing != null) {
      final result = await _repository.updateProduct(existing.id, draft);
      result.fold(
        (failure) => emit(
          state.copyWith(
            isSaving: false,
            actionFailure: failure,
            actionCounter: state.actionCounter + 1,
          ),
        ),
        (product) => emit(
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
        ),
      );
      return;
    }

    final created = await _repository.createProduct(draft);
    await created.fold(
      (failure) async => emit(
        state.copyWith(
          isSaving: false,
          actionFailure: failure,
          actionCounter: state.actionCounter + 1,
        ),
      ),
      (product) async {
        // From here the product exists: record it so any further
        // save updates instead of creating a duplicate.
        var images = const <ProductImage>[];
        var uploadFailed = false;
        Failure? uploadFailure;
        if (pendingImages.isNotEmpty) {
          final uploaded = await _repository.uploadImages(
            product,
            pendingImages,
          );
          uploaded.fold(
            (failure) {
              uploadFailed = true;
              uploadFailure = failure;
            },
            (refreshed) {
              images = refreshed;
            },
          );
        }
        emit(
          state.copyWith(
            isSaving: false,
            details: AdminProductDetails(
              product: product,
              variants: const [],
              images: images,
              categories: state.categories,
            ),
            savedProductId: product.id,
            imageUploadFailedAfterCreate: uploadFailed,
            actionFailure: uploadFailure,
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
