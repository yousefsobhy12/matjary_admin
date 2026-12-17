import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_product_details.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_state.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductsRepository extends Mock implements ProductsRepository {}

const _category = AdminCategory(
  id: 'c1',
  slug: 'electronics',
  nameAr: 'إلكترونيات',
  nameEn: 'Electronics',
  isActive: true,
  sortOrder: 0,
);

AdminProductSummary _summary({String id = 'p1', bool isActive = true}) {
  return AdminProductSummary(
    id: id,
    categoryId: 'c1',
    slug: 'phone-x',
    nameAr: 'هاتف',
    nameEn: 'Phone X',
    price: 800,
    stock: 10,
    isFeatured: false,
    isActive: isActive,
  );
}

const _product = AdminProduct(
  id: 'p1',
  categoryId: 'c1',
  slug: 'phone-x',
  nameAr: 'هاتف',
  nameEn: 'Phone X',
  descriptionAr: 'وصف',
  descriptionEn: 'Description',
  price: 800,
  stock: 10,
  isFeatured: false,
  isActive: true,
);

void main() {
  late _MockProductsRepository repository;

  setUp(() {
    repository = _MockProductsRepository();
  });

  ProductsCubit buildListCubit() => ProductsCubit(
    getProducts: GetProducts(repository),
    repository: repository,
  );

  group('ProductsCubit', () {
    blocTest<ProductsCubit, ProductsState>(
      'load emits the catalog',
      build: () {
        when(() => repository.getCatalog()).thenAnswer(
          (_) async => Right(
            ProductsCatalog(
              products: [
                _summary(),
                _summary(id: 'p2', isActive: false),
              ],
              categories: const [_category],
            ),
          ),
        );
        return buildListCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<ProductsState>().having(
          (state) => state.status,
          'status',
          ProductsStatus.loading,
        ),
        isA<ProductsState>()
            .having((state) => state.status, 'status', ProductsStatus.loaded)
            .having((state) => state.products.length, 'products', 2)
            .having(
              (state) => state.countFor(ProductStatusFilter.inactive),
              'inactive count',
              1,
            ),
      ],
    );

    blocTest<ProductsCubit, ProductsState>(
      'filters and search narrow the visible list',
      build: () {
        when(() => repository.getCatalog()).thenAnswer(
          (_) async => Right(
            ProductsCatalog(
              products: [
                _summary(),
                _summary(id: 'p2', isActive: false),
              ],
              categories: const [_category],
            ),
          ),
        );
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        cubit.setStatusFilter(ProductStatusFilter.inactive);
      },
      verify: (cubit) {
        expect(cubit.state.visibleProducts.single.id, 'p2');
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'toggleActive flips the row and announces',
      build: () {
        when(() => repository.getCatalog()).thenAnswer(
          (_) async => Right(
            ProductsCatalog(
              products: [_summary()],
              categories: const [_category],
            ),
          ),
        );
        when(() => repository.setProductActive('p1', false))
            .thenAnswer((_) async => const Right(null));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.toggleActive(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products.single.isActive, isFalse);
        expect(cubit.state.lastAction, ProductsAction.deactivated);
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'delete refused for a product with orders keeps the row',
      build: () {
        when(() => repository.getCatalog()).thenAnswer(
          (_) async => Right(
            ProductsCatalog(
              products: [_summary()],
              categories: const [_category],
            ),
          ),
        );
        when(() => repository.deleteProduct('p1'))
            .thenAnswer((_) async => const Left(ProductHasOrdersFailure()));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.deleteProduct(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products, hasLength(1));
        expect(cubit.state.actionFailure, isA<ProductHasOrdersFailure>());
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'delete success removes the row',
      build: () {
        when(() => repository.getCatalog()).thenAnswer(
          (_) async => Right(
            ProductsCatalog(
              products: [_summary()],
              categories: const [_category],
            ),
          ),
        );
        when(() => repository.deleteProduct('p1'))
            .thenAnswer((_) async => const Right([]));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.deleteProduct(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products, isEmpty);
        expect(cubit.state.lastAction, ProductsAction.deleted);
      },
    );
  });

  group('ProductEditorCubit', () {
    ProductEditorCubit buildEditor({String? productId = 'p1'}) {
      return ProductEditorCubit(
        productId: productId,
        getProductDetails: GetProductDetails(repository),
        repository: repository,
      );
    }

    void stubDetails() {
      when(() => repository.getProductDetails('p1')).thenAnswer(
        (_) async => const Right(
          AdminProductDetails(
            product: _product,
            variants: [],
            images: [],
            categories: [_category],
          ),
        ),
      );
    }

    blocTest<ProductEditorCubit, ProductEditorState>(
      'new product loads categories only',
      build: () {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const Right([_category]));
        return buildEditor(productId: null);
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, ProductEditorStatus.loaded);
        expect(cubit.state.details, isNull);
        expect(cubit.state.categories, hasLength(1));
      },
    );

    blocTest<ProductEditorCubit, ProductEditorState>(
      'create saves and exposes the new id for navigation',
      build: () {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const Right([_category]));
        when(() => repository.createProduct(any()))
            .thenAnswer((_) async => const Right(_product));
        return buildEditor(productId: null);
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.saveProduct(
          const ProductDraft(
            categoryId: 'c1',
            slug: 'phone-x',
            nameAr: 'هاتف',
            nameEn: 'Phone X',
            descriptionAr: 'وصف',
            descriptionEn: 'Description',
            price: 800,
            stock: 10,
            isFeatured: false,
            isActive: true,
          ),
        );
      },
      verify: (cubit) {
        expect(cubit.state.savedProductId, 'p1');
        expect(cubit.state.lastAction, ProductEditorAction.saved);
      },
    );

    blocTest<ProductEditorCubit, ProductEditorState>(
      'duplicate slug surfaces as an action failure',
      build: () {
        stubDetails();
        when(() => repository.updateProduct(any(), any()))
            .thenAnswer((_) async => const Left(DuplicateValueFailure()));
        return buildEditor();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.saveProduct(
          const ProductDraft(
            categoryId: 'c1',
            slug: 'phone-x',
            nameAr: 'هاتف',
            nameEn: 'Phone X',
            descriptionAr: 'وصف',
            descriptionEn: 'Description',
            price: 800,
            stock: 10,
            isFeatured: false,
            isActive: true,
          ),
        );
      },
      verify: (cubit) {
        expect(cubit.state.actionFailure, isA<DuplicateValueFailure>());
        expect(cubit.state.isSaving, isFalse);
      },
    );

    blocTest<ProductEditorCubit, ProductEditorState>(
      'variant save appends, delete removes',
      build: () {
        stubDetails();
        const variant = ProductVariant(
          id: 'v1',
          productId: 'p1',
          sku: 'PHONE-X-M-1',
          size: 'M',
          priceDelta: 0,
          stock: 3,
          isActive: true,
        );
        when(() => repository.saveVariant(any(), any(), any()))
            .thenAnswer((_) async => const Right(variant));
        when(() => repository.deleteVariant('v1'))
            .thenAnswer((_) async => const Right(null));
        return buildEditor();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.saveVariant(
          null,
          const VariantDraft(
            sku: 'PHONE-X-M-1',
            size: 'M',
            priceDelta: 0,
            stock: 3,
            isActive: true,
          ),
        );
        expect(cubit.state.details!.variants, hasLength(1));
        await cubit.deleteVariant(cubit.state.details!.variants.single);
      },
      verify: (cubit) {
        expect(cubit.state.details!.variants, isEmpty);
        expect(cubit.state.lastAction, ProductEditorAction.variantDeleted);
      },
    );

    blocTest<ProductEditorCubit, ProductEditorState>(
      'delete with orders is refused and the editor stays',
      build: () {
        stubDetails();
        when(() => repository.deleteProduct('p1'))
            .thenAnswer((_) async => const Left(ProductHasOrdersFailure()));
        return buildEditor();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.deleteProduct();
      },
      verify: (cubit) {
        expect(cubit.state.deleted, isFalse);
        expect(cubit.state.actionFailure, isA<ProductHasOrdersFailure>());
      },
    );
  });

  setUpAll(() {
    registerFallbackValue(
      const ProductDraft(
        categoryId: 'c1',
        slug: 'x',
        nameAr: 'x',
        nameEn: 'x',
        descriptionAr: 'x',
        descriptionEn: 'x',
        price: 1,
        stock: 1,
        isFeatured: false,
        isActive: true,
      ),
    );
    registerFallbackValue(
      const VariantDraft(sku: 'x', priceDelta: 0, stock: 1, isActive: true),
    );
  });
}
