import 'dart:math';

import 'package:matjary_admin/features/products/data/models/product_models.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Catalog reads/writes through the S4 admin policies. The browser
/// only holds the publishable key; every write below is gated in
/// Postgres by `is_admin()` policies (column-level grants keep
/// rating fields server-owned), product hard delete goes through
/// the `admin_delete_product` RPC, and image files live in the same
/// public product-images bucket the customer app reads, under the
/// `products/` prefix the storage policies allow.
class SupabaseProductsDataSource {
  SupabaseProductsDataSource(this._client);

  final SupabaseClient _client;

  static const int _productsLimit = 500;
  static const String _imageBucket = 'product-images';

  static const String _summaryColumns =
      'id, category_id, slug, name_ar, name_en, price, '
      'compare_at_price, stock, is_featured, is_active, created_at, '
      'product_images(storage_path, sort_order), product_variants(id)';
  static const String _productColumns =
      'id, category_id, slug, name_ar, name_en, description_ar, '
      'description_en, price, compare_at_price, stock, is_featured, '
      'is_active';
  static const String _categoryColumns =
      'id, slug, name_ar, name_en, is_active, sort_order';
  static const String _variantColumns =
      'id, product_id, sku, size, color_ar, color_en, price_delta, '
      'stock, is_active';
  static const String _imageColumns =
      'id, product_id, storage_path, sort_order';

  String _imageUrlFor(String path) =>
      _client.storage.from(_imageBucket).getPublicUrl(path);

  String? _imageUrlOrNull(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return _imageUrlFor(path);
  }

  Future<List<AdminCategory>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select(_categoryColumns)
        .order('sort_order', ascending: true);
    return [for (final row in rows) categoryFromMap(row)];
  }

  Future<ProductsCatalog> fetchCatalog() async {
    final results = await Future.wait<Object?>([
      _client
          .from('products')
          .select(_summaryColumns)
          .order('created_at', ascending: false)
          .limit(_productsLimit),
      fetchCategories(),
    ]);
    final rows = results[0] as List<Map<String, dynamic>>;
    return ProductsCatalog(
      products: [
        for (final row in rows)
          productSummaryFromMap(row, imageUrlFor: _imageUrlOrNull),
      ],
      categories: results[1] as List<AdminCategory>,
    );
  }

  Future<AdminProductDetails> fetchProductDetails(String productId) async {
    final product = await _client
        .from('products')
        .select(_productColumns)
        .eq('id', productId)
        .maybeSingle();
    if (product == null) {
      // Same code the RPC raises, mapped to a typed failure upstream.
      throw const PostgrestException(message: 'matjary:product_not_found');
    }
    final results = await Future.wait<Object?>([
      _client
          .from('product_variants')
          .select(_variantColumns)
          .eq('product_id', productId)
          .order('created_at', ascending: true),
      _fetchImages(productId),
      fetchCategories(),
    ]);
    final variantRows = results[0] as List<Map<String, dynamic>>;
    return AdminProductDetails(
      product: productFromMap(product),
      variants: [for (final row in variantRows) variantFromMap(row)],
      images: results[1] as List<ProductImage>,
      categories: results[2] as List<AdminCategory>,
    );
  }

  Future<List<ProductImage>> _fetchImages(String productId) async {
    final rows = await _client
        .from('product_images')
        .select(_imageColumns)
        .eq('product_id', productId)
        .order('sort_order', ascending: true);
    return [
      for (final row in rows) imageFromMap(row, imageUrlFor: _imageUrlFor),
    ];
  }

  Future<AdminProduct> createProduct(ProductDraft draft) async {
    final row = await _client
        .from('products')
        .insert(productDraftToMap(draft))
        .select(_productColumns)
        .single();
    return productFromMap(row);
  }

  Future<AdminProduct> updateProduct(
    String productId,
    ProductDraft draft,
  ) async {
    final row = await _client
        .from('products')
        .update(productDraftToMap(draft))
        .eq('id', productId)
        .select(_productColumns)
        .single();
    return productFromMap(row);
  }

  Future<void> setProductActive(String productId, bool isActive) async {
    await _client
        .from('products')
        .update({'is_active': isActive})
        .eq('id', productId);
  }

  /// RPC delete + best-effort file cleanup. Returns the paths whose
  /// file removal failed so the UI can warn about orphans.
  Future<List<String>> deleteProduct(String productId) async {
    final result = await _client.rpc(
      'admin_delete_product',
      params: {'p_product_id': productId},
    );
    final paths = [
      for (final path in (result as List<dynamic>? ?? const []))
        path.toString(),
    ];
    return _removeFiles(paths);
  }

  Future<List<String>> _removeFiles(List<String> paths) async {
    if (paths.isEmpty) return const [];
    try {
      final removed = await _client.storage.from(_imageBucket).remove(paths);
      final removedNames = {for (final file in removed) file.name};
      // The storage API reports the object name (last path segment)
      // for each removed file; anything unreported stays an orphan
      // the admin should hear about.
      return [
        for (final path in paths)
          if (!removedNames.contains(path.split('/').last)) path,
      ];
    } catch (_) {
      return paths;
    }
  }

  Future<ProductVariant> saveVariant(
    String productId,
    String? variantId,
    VariantDraft draft,
  ) async {
    final values = variantDraftToMap(productId, draft);
    final row = variantId == null
        ? await _client
              .from('product_variants')
              .insert(values)
              .select(_variantColumns)
              .single()
        : await _client
              .from('product_variants')
              .update(values)
              .eq('id', variantId)
              .select(_variantColumns)
              .single();
    return variantFromMap(row);
  }

  Future<void> deleteVariant(String variantId) async {
    await _client.from('product_variants').delete().eq('id', variantId);
  }

  Future<List<ProductImage>> uploadImages(
    AdminProduct product,
    List<PickedProductImage> images,
  ) async {
    final existing = await _fetchImages(product.id);
    var nextSortOrder = existing.isEmpty
        ? 0
        : existing.map((image) => image.sortOrder).reduce(max) + 1;
    final random = Random.secure();
    for (final image in images) {
      final unique =
          '${DateTime.now().microsecondsSinceEpoch}-'
          '${random.nextInt(1 << 32).toRadixString(16)}';
      final path = 'products/${product.slug}/$unique.${image.extension}';
      await _client.storage
          .from(_imageBucket)
          .uploadBinary(
            path,
            image.bytes,
            fileOptions: FileOptions(
              contentType: _contentTypeFor(image.extension),
              upsert: false,
            ),
          );
      try {
        await _client.from('product_images').insert({
          'product_id': product.id,
          'storage_path': path,
          'sort_order': nextSortOrder,
        });
      } catch (_) {
        // Do not leave a file the catalog does not know about.
        await _removeFiles([path]);
        rethrow;
      }
      nextSortOrder++;
    }
    return _fetchImages(product.id);
  }

  String _contentTypeFor(String extension) {
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }

  /// Returns the storage path when file removal failed.
  Future<String?> deleteImage(ProductImage image) async {
    await _client.from('product_images').delete().eq('id', image.id);
    final failed = await _removeFiles([image.storagePath]);
    return failed.isEmpty ? null : failed.first;
  }

  Future<List<ProductImage>> reorderImages(
    String productId,
    List<ProductImage> ordered,
  ) async {
    // unique(product_id, sort_order) forbids a direct swap, so park
    // every row at a high offset first, then write the final order.
    const offset = 10000;
    for (var i = 0; i < ordered.length; i++) {
      await _client
          .from('product_images')
          .update({'sort_order': offset + i})
          .eq('id', ordered[i].id);
    }
    for (var i = 0; i < ordered.length; i++) {
      await _client
          .from('product_images')
          .update({'sort_order': i})
          .eq('id', ordered[i].id);
    }
    return _fetchImages(productId);
  }
}
