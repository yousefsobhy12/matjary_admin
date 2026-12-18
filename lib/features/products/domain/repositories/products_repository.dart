import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';

abstract interface class ProductsRepository {
  /// One page of products (active and inactive) for [query],
  /// filtered/searched/paged server-side, with status counts.
  Future<Either<Failure, ProductsPageResult>> getProductsPage(
    ProductsQuery query,
  );

  /// Categories only, for the new-product form.
  Future<Either<Failure, List<AdminCategory>>> getCategories();

  Future<Either<Failure, AdminProductDetails>> getProductDetails(
    String productId,
  );

  Future<Either<Failure, AdminProduct>> createProduct(ProductDraft draft);

  Future<Either<Failure, AdminProduct>> updateProduct(
    String productId,
    ProductDraft draft,
  );

  Future<Either<Failure, void>> setProductActive(
    String productId,
    bool isActive,
  );

  /// Hard delete through the `admin_delete_product` RPC. Refused
  /// with [ProductHasOrdersFailure] when orders reference the
  /// product. On success returns the storage paths whose file
  /// removal failed (usually empty), so the UI can warn about
  /// orphaned files instead of hiding them.
  Future<Either<Failure, List<String>>> deleteProduct(String productId);

  /// Creates ([variantId] null) or updates a variant.
  Future<Either<Failure, ProductVariant>> saveVariant(
    String productId,
    String? variantId,
    VariantDraft draft,
  );

  Future<Either<Failure, void>> deleteVariant(String variantId);

  /// Uploads files to the product-images bucket under
  /// `products/<slug>/` and registers their rows after the current
  /// gallery. Returns the refreshed image list.
  Future<Either<Failure, List<ProductImage>>> uploadImages(
    AdminProduct product,
    List<PickedProductImage> images,
  );

  /// Deletes the image row and its storage file. Returns the
  /// storage path if file removal failed, null on full success.
  Future<Either<Failure, String?>> deleteImage(ProductImage image);

  /// Persists a new gallery order ([ordered] is the full list in
  /// its new order). Returns the refreshed image list.
  Future<Either<Failure, List<ProductImage>>> reorderImages(
    String productId,
    List<ProductImage> ordered,
  );
}
