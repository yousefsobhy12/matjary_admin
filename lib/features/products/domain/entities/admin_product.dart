import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A store category, as the dashboard reads it. The admin sees
/// inactive categories too (S4 admin read policy), so a product in a
/// deactivated category stays editable.
class AdminCategory extends Equatable {
  const AdminCategory({
    required this.id,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.isActive,
    required this.sortOrder,
  });

  final String id;
  final String slug;
  final String nameAr;
  final String nameEn;
  final bool isActive;
  final int sortOrder;

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [id, slug, nameAr, nameEn, isActive, sortOrder];
}

/// One catalog row for the products list. [compareAtPrice] is the
/// pre-discount price the customer app strikes through; the discount
/// percentage is derived, never stored.
class AdminProductSummary extends Equatable {
  const AdminProductSummary({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.price,
    required this.stock,
    required this.isFeatured,
    required this.isActive,
    this.compareAtPrice,
    this.imageUrl,
    this.variantCount = 0,
  });

  final String id;
  final String categoryId;
  final String slug;
  final String nameAr;
  final String nameEn;
  final double price;
  final double? compareAtPrice;
  final int stock;
  final bool isFeatured;
  final bool isActive;

  /// Primary image (lowest sort_order), resolved to a public URL.
  final String? imageUrl;
  final int variantCount;

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// Whole-percent discount, or null when there is no compare-at
  /// price above the selling price.
  int? get discountPercent {
    final compare = compareAtPrice;
    if (compare == null || compare <= price || compare <= 0) return null;
    return ((compare - price) / compare * 100).round();
  }

  bool get isLowStock => stock > 0 && stock <= 5;
  bool get isOutOfStock => stock <= 0;

  AdminProductSummary copyWith({bool? isActive}) {
    return AdminProductSummary(
      id: id,
      categoryId: categoryId,
      slug: slug,
      nameAr: nameAr,
      nameEn: nameEn,
      price: price,
      compareAtPrice: compareAtPrice,
      stock: stock,
      isFeatured: isFeatured,
      isActive: isActive ?? this.isActive,
      imageUrl: imageUrl,
      variantCount: variantCount,
    );
  }

  @override
  List<Object?> get props => [
    id,
    categoryId,
    slug,
    nameAr,
    nameEn,
    price,
    compareAtPrice,
    stock,
    isFeatured,
    isActive,
    imageUrl,
    variantCount,
  ];
}

/// The full editable product. Rating fields are server-owned and
/// deliberately absent: the client has no grant to write them.
class AdminProduct extends Equatable {
  const AdminProduct({
    required this.id,
    required this.categoryId,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.price,
    required this.stock,
    required this.isFeatured,
    required this.isActive,
    this.compareAtPrice,
  });

  final String id;
  final String categoryId;
  final String slug;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final double price;
  final double? compareAtPrice;
  final int stock;
  final bool isFeatured;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    categoryId,
    slug,
    nameAr,
    nameEn,
    descriptionAr,
    descriptionEn,
    price,
    compareAtPrice,
    stock,
    isFeatured,
    isActive,
  ];
}

/// What the product form submits. [slug] is generated from the
/// English name on create and kept stable afterwards, so image
/// paths and any shared links never silently move.
class ProductDraft extends Equatable {
  const ProductDraft({
    required this.categoryId,
    required this.slug,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.price,
    required this.stock,
    required this.isFeatured,
    required this.isActive,
    this.compareAtPrice,
  });

  final String categoryId;
  final String slug;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final double price;
  final double? compareAtPrice;
  final int stock;
  final bool isFeatured;
  final bool isActive;

  @override
  List<Object?> get props => [
    categoryId,
    slug,
    nameAr,
    nameEn,
    descriptionAr,
    descriptionEn,
    price,
    compareAtPrice,
    stock,
    isFeatured,
    isActive,
  ];
}

/// A purchasable variant. The customer pays
/// `product.price + priceDelta`; the form validates that this never
/// goes below zero.
class ProductVariant extends Equatable {
  const ProductVariant({
    required this.id,
    required this.productId,
    required this.sku,
    required this.priceDelta,
    required this.stock,
    required this.isActive,
    this.size,
    this.colorAr,
    this.colorEn,
  });

  final String id;
  final String productId;
  final String sku;
  final String? size;
  final String? colorAr;
  final String? colorEn;
  final double priceDelta;
  final int stock;
  final bool isActive;

  String labelFor(String languageCode) {
    final color = languageCode == 'ar' ? colorAr : colorEn;
    return [
      if (size != null && size!.isNotEmpty) size!,
      if (color != null && color.isNotEmpty) color,
    ].join(' · ');
  }

  @override
  List<Object?> get props => [
    id,
    productId,
    sku,
    size,
    colorAr,
    colorEn,
    priceDelta,
    stock,
    isActive,
  ];
}

class VariantDraft extends Equatable {
  const VariantDraft({
    required this.sku,
    required this.priceDelta,
    required this.stock,
    required this.isActive,
    this.size,
    this.colorAr,
    this.colorEn,
  });

  final String sku;
  final String? size;
  final String? colorAr;
  final String? colorEn;
  final double priceDelta;
  final int stock;
  final bool isActive;

  @override
  List<Object?> get props => [
    sku,
    size,
    colorAr,
    colorEn,
    priceDelta,
    stock,
    isActive,
  ];
}

/// One gallery image row. The primary image in the customer app is
/// the lowest [sortOrder].
class ProductImage extends Equatable {
  const ProductImage({
    required this.id,
    required this.productId,
    required this.storagePath,
    required this.sortOrder,
    required this.url,
  });

  final String id;
  final String productId;
  final String storagePath;
  final int sortOrder;
  final String url;

  @override
  List<Object?> get props => [id, productId, storagePath, sortOrder, url];
}

/// A file picked on the admin's device, ready to upload.
class PickedProductImage extends Equatable {
  const PickedProductImage({
    required this.name,
    required this.extension,
    required this.bytes,
  });

  final String name;

  /// Lowercase, without the dot: webp, jpg, jpeg or png.
  final String extension;
  final Uint8List bytes;

  @override
  List<Object?> get props => [name, extension, bytes.length];
}

/// One server-side page request for the products list. Filtering,
/// searching and paging all happen in Postgres, so the dashboard
/// only ever loads one page at a time (lazy loading) however big
/// the catalog grows.
class ProductsQuery extends Equatable {
  const ProductsQuery({
    this.page = 0,
    this.pageSize = defaultPageSize,
    this.categoryId,
    this.status = ProductStatusFilter.all,
    this.searchText = '',
  });

  /// Small on purpose: a category holds roughly 6-10 products,
  /// so a bigger page would load a whole category at once when
  /// switching chips. Eight keeps lazy loading visible even
  /// inside one category (electronics: 8, then scroll for the
  /// rest) while still filling a dashboard screen of rows.
  static const int defaultPageSize = 8;

  final int page;
  final int pageSize;

  /// Null means "all categories".
  final String? categoryId;
  final ProductStatusFilter status;

  /// Raw typed text; normalization and the two-character minimum
  /// are applied when the query is built (see search_normalizer).
  final String searchText;

  ProductsQuery copyWith({
    int? page,
    String? categoryId,
    bool clearCategoryId = false,
    ProductStatusFilter? status,
    String? searchText,
  }) {
    return ProductsQuery(
      page: page ?? this.page,
      pageSize: pageSize,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      status: status ?? this.status,
      searchText: searchText ?? this.searchText,
    );
  }

  @override
  List<Object?> get props => [page, pageSize, categoryId, status, searchText];
}

/// Active/inactive totals for the status chips. They respect the
/// current search and category filter, but not the status filter
/// itself, so each chip shows what tapping it would reveal.
class ProductStatusCounts extends Equatable {
  const ProductStatusCounts({this.active = 0, this.inactive = 0});

  final int active;
  final int inactive;

  int get all => active + inactive;

  int countFor(ProductStatusFilter status) => switch (status) {
    ProductStatusFilter.all => all,
    ProductStatusFilter.active => active,
    ProductStatusFilter.inactive => inactive,
  };

  ProductStatusCounts copyWith({int? active, int? inactive}) {
    return ProductStatusCounts(
      active: active ?? this.active,
      inactive: inactive ?? this.inactive,
    );
  }

  @override
  List<Object?> get props => [active, inactive];
}

/// One loaded page plus the totals the list UI needs.
class ProductsPageResult extends Equatable {
  const ProductsPageResult({
    required this.products,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.counts,
  });

  final List<AdminProductSummary> products;

  /// Rows matching the full query (search + category + status).
  final int totalCount;
  final int page;
  final int pageSize;
  final ProductStatusCounts counts;

  bool get hasMore => (page + 1) * pageSize < totalCount;

  @override
  List<Object?> get props => [products, totalCount, page, pageSize, counts];
}

/// Everything the product editor needs in one load.
class AdminProductDetails extends Equatable {
  const AdminProductDetails({
    required this.product,
    required this.variants,
    required this.images,
    required this.categories,
  });

  final AdminProduct product;
  final List<ProductVariant> variants;

  /// Sorted by sort_order; the first is the primary image.
  final List<ProductImage> images;
  final List<AdminCategory> categories;

  @override
  List<Object?> get props => [product, variants, images, categories];
}

enum ProductStatusFilter { all, active, inactive }

/// URL-safe slug from an English product name:
/// "Samsung Galaxy S10!" -> "samsung-galaxy-s10".
String slugify(String name) {
  final lowered = name.trim().toLowerCase();
  final dashed = lowered.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  return dashed.replaceAll(RegExp(r'^-+|-+$'), '');
}

/// A unique-enough SKU for a new variant, derived from the product
/// slug and the variant label, with a short suffix so two variants
/// with the same label do not collide on the unique constraint.
String generateSku({
  required String productSlug,
  String? size,
  String? colorEn,
  required String suffix,
}) {
  final parts = [
    productSlug,
    if (size != null && size.trim().isNotEmpty) slugify(size),
    if (colorEn != null && colorEn.trim().isNotEmpty) slugify(colorEn),
    suffix,
  ].where((part) => part.isNotEmpty);
  return parts.join('-').toUpperCase();
}
