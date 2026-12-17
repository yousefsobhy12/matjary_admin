import 'package:flutter_test/flutter_test.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/data/models/product_models.dart';
import 'package:matjary_admin/features/products/data/repositories/products_repository_impl.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/product_form_validation.dart';

AdminProductSummary _summary({
  String id = 'p1',
  String categoryId = 'c1',
  String slug = 'phone-x',
  String nameAr = 'هاتف',
  String nameEn = 'Phone X',
  double price = 800,
  double? compareAtPrice = 1000,
  int stock = 10,
  bool isActive = true,
}) {
  return AdminProductSummary(
    id: id,
    categoryId: categoryId,
    slug: slug,
    nameAr: nameAr,
    nameEn: nameEn,
    price: price,
    compareAtPrice: compareAtPrice,
    stock: stock,
    isFeatured: false,
    isActive: isActive,
  );
}

void main() {
  group('discount and stock helpers', () {
    test('discount percent from compare-at price', () {
      expect(_summary().discountPercent, 20);
      expect(_summary(compareAtPrice: null).discountPercent, isNull);
      expect(_summary(price: 1000).discountPercent, isNull);
    });

    test('low and out of stock', () {
      expect(_summary(stock: 0).isOutOfStock, isTrue);
      expect(_summary(stock: 5).isLowStock, isTrue);
      expect(_summary(stock: 6).isLowStock, isFalse);
    });
  });

  group('filterProducts', () {
    final products = [
      _summary(),
      _summary(
        id: 'p2',
        categoryId: 'c2',
        slug: 'shoes',
        nameAr: 'حذاء',
        nameEn: 'Shoes',
        isActive: false,
      ),
    ];

    test('filters by status', () {
      expect(
        filterProducts(products, status: ProductStatusFilter.active),
        hasLength(1),
      );
      expect(
        filterProducts(products, status: ProductStatusFilter.inactive),
        hasLength(1),
      );
      expect(filterProducts(products), hasLength(2));
    });

    test('filters by category', () {
      expect(filterProducts(products, categoryId: 'c2').single.id, 'p2');
    });

    test('searches Arabic, English and slug', () {
      expect(filterProducts(products, query: 'حذاء').single.id, 'p2');
      expect(filterProducts(products, query: 'phone').single.id, 'p1');
      expect(filterProducts(products, query: 'SHOES').single.id, 'p2');
      expect(filterProducts(products, query: 'nothing'), isEmpty);
    });
  });

  group('slugify and SKU', () {
    test('slugify makes a URL-safe slug', () {
      expect(slugify('Samsung Galaxy S10!'), 'samsung-galaxy-s10');
      expect(slugify('  Test  Product 2026 '), 'test-product-2026');
      expect(slugify('!!!'), '');
    });

    test('generateSku combines slug, label and suffix', () {
      expect(
        generateSku(
          productSlug: 'phone-x',
          size: 'XL',
          colorEn: 'Dark Blue',
          suffix: 'A1B2',
        ),
        'PHONE-X-XL-DARK-BLUE-A1B2',
      );
      expect(generateSku(productSlug: 'phone-x', suffix: 'Z9'), 'PHONE-X-Z9');
    });
  });

  group('product form validation', () {
    ProductFormValues values({
      String nameAr = 'منتج',
      String nameEn = 'Product',
      String price = '100',
      String compareAt = '',
      String stock = '5',
      String? categoryId = 'c1',
      String slug = 'product',
    }) {
      return ProductFormValues(
        nameAr: nameAr,
        nameEn: nameEn,
        descriptionAr: 'وصف',
        descriptionEn: 'Description',
        categoryId: categoryId,
        slug: slug,
        priceText: price,
        compareAtText: compareAt,
        stockText: stock,
      );
    }

    test('valid form passes', () {
      expect(validateProductForm(values(compareAt: '150')), isEmpty);
    });

    test('required fields and category', () {
      final errors = validateProductForm(
        values(nameAr: '', categoryId: null, slug: ''),
      );
      expect(errors, contains(ProductFormError.nameArRequired));
      expect(errors, contains(ProductFormError.categoryRequired));
      expect(errors, contains(ProductFormError.slugRequired));
    });

    test('compare-at must be above price', () {
      expect(
        validateProductForm(values(price: '100', compareAt: '100')),
        contains(ProductFormError.compareAtNotGreater),
      );
      expect(
        validateProductForm(values(price: '100', compareAt: '90')),
        contains(ProductFormError.compareAtNotGreater),
      );
    });

    test('negative price and stock are refused', () {
      expect(
        validateProductForm(values(price: '-1')),
        contains(ProductFormError.priceNegative),
      );
      expect(
        validateProductForm(values(stock: '-2')),
        contains(ProductFormError.stockNegative),
      );
      expect(
        validateProductForm(values(price: 'abc')),
        contains(ProductFormError.priceInvalid),
      );
    });

    test('Arabic-Indic digits and comma decimals parse', () {
      expect(parseAmount('١٢٥'), 125);
      expect(parseAmount('99,5'), 99.5);
      expect(parseAmount(''), isNull);
    });
  });

  group('variant form validation', () {
    VariantFormValues values({
      String size = 'M',
      String colorEn = '',
      String delta = '10',
      String stock = '3',
      double productPrice = 100,
    }) {
      return VariantFormValues(
        sku: 'SKU-1',
        size: size,
        colorEn: colorEn,
        priceDeltaText: delta,
        stockText: stock,
        productPrice: productPrice,
      );
    }

    test('valid variant passes, negative delta within price ok', () {
      expect(validateVariantForm(values(delta: '-50')), isEmpty);
    });

    test('size or English color is required', () {
      expect(
        validateVariantForm(values(size: '', colorEn: '')),
        contains(VariantFormError.sizeOrColorRequired),
      );
      expect(validateVariantForm(values(size: '', colorEn: 'Red')), isEmpty);
    });

    test('final price cannot go below zero', () {
      expect(
        validateVariantForm(values(delta: '-150')),
        contains(VariantFormError.finalPriceNegative),
      );
    });
  });

  group('image pick validation', () {
    test('allowed types within 2 MB pass', () {
      expect(validatePickedImage('webp', 1024), isNull);
      expect(validatePickedImage('JPG', maxProductImageBytes), isNull);
    });

    test('oversize and wrong type are refused', () {
      expect(
        validatePickedImage('png', maxProductImageBytes + 1),
        ImagePickError.tooLarge,
      );
      expect(validatePickedImage('gif', 1024), ImagePickError.unsupportedType);
    });
  });

  group('model parsing', () {
    test('summary picks the lowest sort_order image and counts variants', () {
      final summary = productSummaryFromMap({
        'id': 'p1',
        'category_id': 'c1',
        'slug': 'phone-x',
        'name_ar': 'هاتف',
        'name_en': 'Phone X',
        'price': '800.00',
        'compare_at_price': 1000,
        'stock': 4,
        'is_featured': true,
        'is_active': false,
        'product_images': [
          {'storage_path': 'products/phone-x/2.webp', 'sort_order': 1},
          {'storage_path': 'products/phone-x/1.webp', 'sort_order': 0},
        ],
        'product_variants': [
          {'id': 'v1'},
          {'id': 'v2'},
        ],
      }, imageUrlFor: (path) => 'https://example.test/$path');
      expect(summary.price, 800);
      expect(summary.imageUrl, endsWith('1.webp'));
      expect(summary.variantCount, 2);
      expect(summary.isActive, isFalse);
      expect(summary.discountPercent, 20);
    });

    test('draft maps carry exactly the writable columns', () {
      final map = productDraftToMap(
        const ProductDraft(
          categoryId: 'c1',
          slug: 'phone-x',
          nameAr: 'هاتف',
          nameEn: 'Phone X',
          descriptionAr: 'وصف',
          descriptionEn: 'Description',
          price: 800,
          stock: 4,
          isFeatured: false,
          isActive: true,
        ),
      );
      expect(map.keys, isNot(contains('rating')));
      expect(map.keys, isNot(contains('id')));
      expect(map['compare_at_price'], isNull);
    });
  });

  group('failure mapping', () {
    test('RPC codes map to typed failures', () {
      expect(
        mapProductsFailure(Exception('matjary:product_has_orders')),
        isA<ProductHasOrdersFailure>(),
      );
      expect(
        mapProductsFailure(Exception('matjary:product_not_found')),
        isA<ProductNotFoundFailure>(),
      );
      expect(
        mapProductsFailure(Exception('matjary:not_admin')),
        isA<NotAdminFailure>(),
      );
    });

    test('constraint violations map to typed failures', () {
      expect(
        mapProductsFailure(
          Exception(
            '23505 duplicate key value violates unique constraint '
            '"products_slug_key"',
          ),
        ),
        isA<DuplicateValueFailure>(),
      );
      expect(
        mapProductsFailure(
          Exception('23514 new row violates check constraint'),
        ),
        isA<InvalidProductDataFailure>(),
      );
    });
  });
}
