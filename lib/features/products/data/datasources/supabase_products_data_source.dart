import 'dart:math';

import 'package:matjary_admin/core/config/supabase_config.dart';
import 'package:matjary_admin/features/products/data/datasources/product_image_storage.dart';
import 'package:matjary_admin/features/products/data/models/product_models.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/search_normalizer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Catalog reads/writes through the S4 admin policies. The browser
/// only holds the publishable key; every write below is gated in
/// Postgres by `is_admin()` policies (column-level grants keep
/// rating fields server-owned), product hard delete goes through
/// the `admin_delete_product` RPC, and image files live in the same
/// public product-images bucket the customer app reads, under the
/// `products/` prefix the storage policies allow.
class SupabaseProductsDataSource {
  SupabaseProductsDataSource(this._client, {ProductImageStorage? imageStorage})
    : _imageStorage =
          imageStorage ??
          ProductImageStorage(
            baseUrl: SupabaseConfig.url,
            publishableKey: SupabaseConfig.publishableKey,
            accessToken: () => _client.auth.currentSession?.accessToken,
          );

  final SupabaseClient _client;

  /// Raw binary storage calls; see [ProductImageStorage] for why
  /// the SDK multipart upload is not used here.
  final ProductImageStorage _imageStorage;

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

  /// One page of the catalog, newest first. Search, category and
  /// status filters and the page window all run in Postgres, so
  /// the list lazy-loads instead of fetching the whole catalog.
  /// Search matches either language's normalized name exactly like
  /// the customer app (ايفون / أيفون / آيفون are the same term),
  /// and only starts at two typed characters.
  Future<ProductsPageResult> fetchProductsPage(ProductsQuery query) async {
    final term = productSearchTerm(query.searchText);

    PostgrestFilterBuilder<List<Map<String, dynamic>>> filtered(
      String columns, {
      bool? isActive,
    }) {
      var filter = _client.from('products').select(columns);
      if (query.categoryId != null) {
        filter = filter.eq('category_id', query.categoryId!);
      }
      if (isActive != null) {
        filter = filter.eq('is_active', isActive);
      }
      if (term.isNotEmpty) {
        filter = filter.or(
          'name_ar_search.ilike.*$term*,name_en_search.ilike.*$term*',
        );
      }
      return filter;
    }

    final statusActive = switch (query.status) {
      ProductStatusFilter.all => null,
      ProductStatusFilter.active => true,
      ProductStatusFilter.inactive => false,
    };
    final from = query.page * query.pageSize;

    // Page rows + exact total in one request; the two chip counts
    // are head-only count queries respecting search + category
    // (not the status filter, so each chip previews its own list).
    final results = await Future.wait<Object?>([
      filtered(_summaryColumns, isActive: statusActive)
          // id breaks created_at ties (seed rows share a timestamp)
          // so pages never duplicate or skip a row.
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .range(from, from + query.pageSize - 1)
          .count(CountOption.exact),
      filtered('id', isActive: true).count(CountOption.exact),
      filtered('id', isActive: false).count(CountOption.exact),
    ]);
    final page = results[0] as PostgrestResponse<List<Map<String, dynamic>>>;
    final active = results[1] as PostgrestResponse<List<Map<String, dynamic>>>;
    final inactive =
        results[2] as PostgrestResponse<List<Map<String, dynamic>>>;

    return ProductsPageResult(
      products: [
        for (final row in page.data)
          productSummaryFromMap(row, imageUrlFor: _imageUrlOrNull),
      ],
      totalCount: page.count,
      page: query.page,
      pageSize: query.pageSize,
      counts: ProductStatusCounts(
        active: active.count,
        inactive: inactive.count,
      ),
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
      final removed = await _imageStorage.remove(paths);
      final removedNames = removed.toSet();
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
      final unique = uniqueImageSuffix(
        random,
        DateTime.now().microsecondsSinceEpoch,
      );
      final path = 'products/${product.slug}/$unique.${image.extension}';
      await _imageStorage.upload(
        path: path,
        bytes: image.bytes,
        contentType: _contentTypeFor(image.extension),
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


/// Unique storage file name suffix: timestamp + 62 random bits.
///
/// Web-safe on purpose: on the web `1 << 32` evaluates to 0
/// (32-bit shift semantics), so `nextInt(1 << 32)` threw
/// `RangeError: max must be in range 0 < max ≤ 2^32, was 0`
/// before any upload was attempted — the S4 image-upload bug.
/// `1 << 31` is exact on web and native alike.
String uniqueImageSuffix(Random random, int microsecondsSinceEpoch) {
  final hi = random.nextInt(1 << 31).toRadixString(16).padLeft(8, '0');
  final lo = random.nextInt(1 << 31).toRadixString(16).padLeft(8, '0');
  return '$microsecondsSinceEpoch-$hi$lo';
}
