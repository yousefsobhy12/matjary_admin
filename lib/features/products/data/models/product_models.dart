import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';

/// Row parsing for the catalog tables. Numeric columns arrive as
/// int, double or String depending on the value, so everything goes
/// through [_toDouble] like the customer app's models.

double _toDouble(Object? value) {
  return switch (value) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text) ?? 0,
    _ => 0,
  };
}

double? _toDoubleOrNull(Object? value) =>
    value == null ? null : _toDouble(value);

int _toInt(Object? value) {
  return switch (value) {
    final num number => number.toInt(),
    final String text => int.tryParse(text) ?? 0,
    _ => 0,
  };
}

AdminCategory categoryFromMap(Map<String, dynamic> row) {
  return AdminCategory(
    id: row['id'] as String,
    slug: row['slug'] as String? ?? '',
    nameAr: row['name_ar'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    isActive: row['is_active'] as bool? ?? true,
    sortOrder: _toInt(row['sort_order']),
  );
}

AdminProductSummary productSummaryFromMap(
  Map<String, dynamic> row, {
  required String? Function(String? path) imageUrlFor,
}) {
  final images =
      (row['product_images'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>()
        ..sort(
          (a, b) => _toInt(a['sort_order']).compareTo(_toInt(b['sort_order'])),
        );
  final variants = row['product_variants'] as List<dynamic>? ?? const [];
  return AdminProductSummary(
    id: row['id'] as String,
    categoryId: row['category_id'] as String? ?? '',
    slug: row['slug'] as String? ?? '',
    nameAr: row['name_ar'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    price: _toDouble(row['price']),
    compareAtPrice: _toDoubleOrNull(row['compare_at_price']),
    stock: _toInt(row['stock']),
    isFeatured: row['is_featured'] as bool? ?? false,
    isActive: row['is_active'] as bool? ?? true,
    imageUrl: images.isEmpty
        ? null
        : imageUrlFor(images.first['storage_path'] as String?),
    variantCount: variants.length,
  );
}

AdminProduct productFromMap(Map<String, dynamic> row) {
  return AdminProduct(
    id: row['id'] as String,
    categoryId: row['category_id'] as String? ?? '',
    slug: row['slug'] as String? ?? '',
    nameAr: row['name_ar'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    descriptionAr: row['description_ar'] as String? ?? '',
    descriptionEn: row['description_en'] as String? ?? '',
    price: _toDouble(row['price']),
    compareAtPrice: _toDoubleOrNull(row['compare_at_price']),
    stock: _toInt(row['stock']),
    isFeatured: row['is_featured'] as bool? ?? false,
    isActive: row['is_active'] as bool? ?? true,
  );
}

ProductVariant variantFromMap(Map<String, dynamic> row) {
  return ProductVariant(
    id: row['id'] as String,
    productId: row['product_id'] as String? ?? '',
    sku: row['sku'] as String? ?? '',
    size: row['size'] as String?,
    colorAr: row['color_ar'] as String?,
    colorEn: row['color_en'] as String?,
    priceDelta: _toDouble(row['price_delta']),
    stock: _toInt(row['stock']),
    isActive: row['is_active'] as bool? ?? true,
  );
}

ProductImage imageFromMap(
  Map<String, dynamic> row, {
  required String Function(String path) imageUrlFor,
}) {
  final path = row['storage_path'] as String? ?? '';
  return ProductImage(
    id: row['id'] as String,
    productId: row['product_id'] as String? ?? '',
    storagePath: path,
    sortOrder: _toInt(row['sort_order']),
    url: imageUrlFor(path),
  );
}

Map<String, dynamic> productDraftToMap(ProductDraft draft) {
  return {
    'category_id': draft.categoryId,
    'slug': draft.slug,
    'name_ar': draft.nameAr,
    'name_en': draft.nameEn,
    'description_ar': draft.descriptionAr,
    'description_en': draft.descriptionEn,
    'price': draft.price,
    'compare_at_price': draft.compareAtPrice,
    'stock': draft.stock,
    'is_featured': draft.isFeatured,
    'is_active': draft.isActive,
  };
}

Map<String, dynamic> variantDraftToMap(String productId, VariantDraft draft) {
  return {
    'product_id': productId,
    'sku': draft.sku,
    'size': draft.size,
    'color_ar': draft.colorAr,
    'color_en': draft.colorEn,
    'price_delta': draft.priceDelta,
    'stock': draft.stock,
    'is_active': draft.isActive,
  };
}
