// Pure form validation for the product/variant editors, kept out
// of the widgets so every rule is unit-tested. The database
// re-checks all of these (check constraints); this layer exists so
// the admin gets a clear message before a round trip.

enum ProductFormError {
  nameArRequired,
  nameEnRequired,
  descriptionArRequired,
  descriptionEnRequired,
  categoryRequired,
  slugRequired,
  priceInvalid,
  priceNegative,
  compareAtInvalid,
  compareAtNotGreater,
  stockInvalid,
  stockNegative,
}

class ProductFormValues {
  const ProductFormValues({
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.categoryId,
    required this.slug,
    required this.priceText,
    required this.compareAtText,
    required this.stockText,
  });

  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final String? categoryId;
  final String slug;
  final String priceText;
  final String compareAtText;
  final String stockText;

  double? get price => parseAmount(priceText);
  double? get compareAtPrice =>
      compareAtText.trim().isEmpty ? null : parseAmount(compareAtText);
  int? get stock => int.tryParse(stockText.trim());
}

/// Accepts Western and Arabic-Indic digits and a comma decimal
/// separator, since the admin may type either.
double? parseAmount(String text) {
  final normalized = text
      .trim()
      .replaceAll(',', '.')
      .replaceAllMapped(
        RegExp(r'[٠-٩]'),
        (match) => '${match.group(0)!.codeUnitAt(0) - 0x660}',
      );
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}

List<ProductFormError> validateProductForm(ProductFormValues values) {
  final errors = <ProductFormError>[];
  if (values.nameAr.trim().isEmpty) {
    errors.add(ProductFormError.nameArRequired);
  }
  if (values.nameEn.trim().isEmpty) {
    errors.add(ProductFormError.nameEnRequired);
  }
  if (values.descriptionAr.trim().isEmpty) {
    errors.add(ProductFormError.descriptionArRequired);
  }
  if (values.descriptionEn.trim().isEmpty) {
    errors.add(ProductFormError.descriptionEnRequired);
  }
  if (values.categoryId == null || values.categoryId!.isEmpty) {
    errors.add(ProductFormError.categoryRequired);
  }
  if (values.slug.trim().isEmpty) {
    errors.add(ProductFormError.slugRequired);
  }
  final price = values.price;
  if (price == null) {
    errors.add(ProductFormError.priceInvalid);
  } else if (price < 0) {
    errors.add(ProductFormError.priceNegative);
  }
  if (values.compareAtText.trim().isNotEmpty) {
    final compare = values.compareAtPrice;
    if (compare == null) {
      errors.add(ProductFormError.compareAtInvalid);
    } else if (price != null && compare <= price) {
      errors.add(ProductFormError.compareAtNotGreater);
    }
  }
  final stock = values.stock;
  if (stock == null) {
    errors.add(ProductFormError.stockInvalid);
  } else if (stock < 0) {
    errors.add(ProductFormError.stockNegative);
  }
  return errors;
}

enum VariantFormError {
  skuRequired,
  sizeOrColorRequired,
  priceDeltaInvalid,
  finalPriceNegative,
  stockInvalid,
  stockNegative,
}

class VariantFormValues {
  const VariantFormValues({
    required this.sku,
    required this.size,
    required this.colorEn,
    required this.priceDeltaText,
    required this.stockText,
    required this.productPrice,
  });

  final String sku;
  final String size;
  final String colorEn;
  final String priceDeltaText;
  final String stockText;

  /// Current product price, for the final-price check.
  final double productPrice;

  double? get priceDelta =>
      priceDeltaText.trim().isEmpty ? 0 : parseAmount(priceDeltaText);
  int? get stock => int.tryParse(stockText.trim());
}

List<VariantFormError> validateVariantForm(VariantFormValues values) {
  final errors = <VariantFormError>[];
  if (values.sku.trim().isEmpty) {
    errors.add(VariantFormError.skuRequired);
  }
  if (values.size.trim().isEmpty && values.colorEn.trim().isEmpty) {
    errors.add(VariantFormError.sizeOrColorRequired);
  }
  final delta = values.priceDelta;
  if (delta == null) {
    errors.add(VariantFormError.priceDeltaInvalid);
  } else if (values.productPrice + delta < 0) {
    errors.add(VariantFormError.finalPriceNegative);
  }
  final stock = values.stock;
  if (stock == null) {
    errors.add(VariantFormError.stockInvalid);
  } else if (stock < 0) {
    errors.add(VariantFormError.stockNegative);
  }
  return errors;
}

/// Image upload rules mirroring the bucket: JPG/PNG/WebP, 2 MB cap.
const int maxProductImageBytes = 2 * 1024 * 1024;
const Set<String> allowedProductImageExtensions = {
  'jpg',
  'jpeg',
  'png',
  'webp',
};

enum ImagePickError { unsupportedType, tooLarge }

ImagePickError? validatePickedImage(String extension, int byteLength) {
  if (!allowedProductImageExtensions.contains(extension.toLowerCase())) {
    return ImagePickError.unsupportedType;
  }
  if (byteLength > maxProductImageBytes) {
    return ImagePickError.tooLarge;
  }
  return null;
}
