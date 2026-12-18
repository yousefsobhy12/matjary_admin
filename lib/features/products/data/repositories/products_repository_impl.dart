import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/data/datasources/product_image_storage.dart';
import 'package:matjary_admin/features/products/data/datasources/supabase_products_data_source.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._dataSource);

  /// `null` when the app started without the Supabase dart-defines.
  final SupabaseProductsDataSource? _dataSource;

  @override
  Future<Either<Failure, ProductsPageResult>> getProductsPage(
    ProductsQuery query,
  ) => _guard((dataSource) => dataSource.fetchProductsPage(query));

  @override
  Future<Either<Failure, List<AdminCategory>>> getCategories() =>
      _guard((dataSource) => dataSource.fetchCategories());

  @override
  Future<Either<Failure, AdminProductDetails>> getProductDetails(
    String productId,
  ) => _guard((dataSource) => dataSource.fetchProductDetails(productId));

  @override
  Future<Either<Failure, AdminProduct>> createProduct(ProductDraft draft) =>
      _guard((dataSource) => dataSource.createProduct(draft));

  @override
  Future<Either<Failure, AdminProduct>> updateProduct(
    String productId,
    ProductDraft draft,
  ) => _guard((dataSource) => dataSource.updateProduct(productId, draft));

  @override
  Future<Either<Failure, void>> setProductActive(
    String productId,
    bool isActive,
  ) => _guard((dataSource) => dataSource.setProductActive(productId, isActive));

  @override
  Future<Either<Failure, List<String>>> deleteProduct(String productId) =>
      _guard((dataSource) => dataSource.deleteProduct(productId));

  @override
  Future<Either<Failure, ProductVariant>> saveVariant(
    String productId,
    String? variantId,
    VariantDraft draft,
  ) => _guard(
    (dataSource) => dataSource.saveVariant(productId, variantId, draft),
  );

  @override
  Future<Either<Failure, void>> deleteVariant(String variantId) =>
      _guard((dataSource) => dataSource.deleteVariant(variantId));

  @override
  Future<Either<Failure, List<ProductImage>>> uploadImages(
    AdminProduct product,
    List<PickedProductImage> images,
  ) => _guard((dataSource) => dataSource.uploadImages(product, images));

  @override
  Future<Either<Failure, String?>> deleteImage(ProductImage image) =>
      _guard((dataSource) => dataSource.deleteImage(image));

  @override
  Future<Either<Failure, List<ProductImage>>> reorderImages(
    String productId,
    List<ProductImage> ordered,
  ) => _guard((dataSource) => dataSource.reorderImages(productId, ordered));

  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function(SupabaseProductsDataSource dataSource) run,
  ) async {
    final dataSource = _dataSource;
    if (dataSource == null) return const Left(NotConfiguredFailure());
    try {
      return Right(await run(dataSource));
    } catch (error) {
      return Left(mapProductsFailure(error));
    }
  }
}

/// The RPC raises stable `matjary:<code>` messages and Postgres
/// reports constraint violations with stable SQLSTATE codes; map
/// both to typed failures so the UI shows localized text, never raw
/// SQL. Top-level so the mapping is unit-testable.
Failure mapProductsFailure(Object error) {
  if (error is ProductImageStorageException) {
    return ImageStorageFailure(error.detail);
  }
  final text = error.toString();
  if (text.contains('matjary:not_admin')) {
    return const NotAdminFailure();
  }
  if (text.contains('matjary:product_has_orders')) {
    return const ProductHasOrdersFailure();
  }
  if (text.contains('matjary:product_not_found')) {
    return const ProductNotFoundFailure();
  }
  if (text.contains('23505') ||
      text.contains('products_slug_key') ||
      text.contains('product_variants_sku_key') ||
      text.contains('duplicate key')) {
    return const DuplicateValueFailure();
  }
  if (text.contains('23514') || text.contains('violates check constraint')) {
    return const InvalidProductDataFailure();
  }
  if (text.contains('StorageException')) {
    return ImageStorageFailure(
      text.length > 220 ? '${text.substring(0, 220)}…' : text,
    );
  }
  final lower = text.toLowerCase();
  if (lower.contains('socket') ||
      lower.contains('failed host lookup') ||
      lower.contains('connection') ||
      lower.contains('clientexception')) {
    return const NetworkFailure();
  }
  return UnexpectedFailure(text);
}
