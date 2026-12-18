import 'dart:async';
import 'dart:typed_data';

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

ProductsPageResult _page(
  List<AdminProductSummary> products, {
  int totalCount = 2,
  int page = 0,
  int pageSize = ProductsQuery.defaultPageSize,
  ProductStatusCounts counts = const ProductStatusCounts(
    active: 1,
    inactive: 1,
  ),
}) {
  return ProductsPageResult(
    products: products,
    totalCount: totalCount,
    page: page,
    pageSize: pageSize,
    counts: counts,
  );
}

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
    void stubFirstPage() {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([_category]));
      when(() => repository.getProductsPage(any())).thenAnswer(
        (_) async =>
            Right(_page([_summary(), _summary(id: 'p2', isActive: false)])),
      );
    }

    blocTest<ProductsCubit, ProductsState>(
      'load emits the first page with counts',
      build: () {
        stubFirstPage();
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
            )
            .having((state) => state.hasMore, 'hasMore', isFalse),
      ],
    );

    test('loadMore appends the next page and de-dupes', () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([_category]));
      final queries = <ProductsQuery>[];
      when(() => repository.getProductsPage(any())).thenAnswer((invocation) {
        final query = invocation.positionalArguments.single as ProductsQuery;
        queries.add(query);
        return Future.value(
          Right(
            query.page == 0
                ? _page([_summary()], totalCount: 3, pageSize: 2)
                : _page(
                    [_summary(), _summary(id: 'p2')],
                    totalCount: 3,
                    page: 1,
                    pageSize: 2,
                  ),
          ),
        );
      });
      final cubit = buildListCubit();
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(queries.map((query) => query.page), [0, 1]);
      expect(cubit.state.products.map((product) => product.id), ['p1', 'p2']);
      expect(cubit.state.hasMore, isFalse);
      await cubit.close();
    });

    test(
      'category switch lazy-loads one small page, not the category',
      () async {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const Right([_category]));
        final queries = <ProductsQuery>[];
        when(() => repository.getProductsPage(any())).thenAnswer((invocation) {
          final query = invocation.positionalArguments.single as ProductsQuery;
          queries.add(query);
          // Electronics has 10 products: page 0 is one lazy page of
          // 8 with more behind it, never the whole category at once.
          final inCategory = query.categoryId != null;
          return Future.value(
            Right(
              _page(
                [
                  for (var i = 0; i < query.pageSize; i++)
                    _summary(id: 'p${query.page * query.pageSize + i}'),
                ],
                totalCount: inCategory ? 10 : 56,
                page: query.page,
                pageSize: query.pageSize,
              ),
            ),
          );
        });
        final cubit = buildListCubit();
        await cubit.load();
        expect(ProductsQuery.defaultPageSize, 8);
        expect(cubit.state.products, hasLength(8));
        expect(cubit.state.hasMore, isTrue);

        cubit.setCategoryFilter('c1');
        await Future<void>.delayed(Duration.zero);
        // Exactly one new request: page zero of the category.
        expect(queries, hasLength(2));
        expect(queries.last.categoryId, 'c1');
        expect(queries.last.page, 0);
        expect(queries.last.pageSize, 8);
        expect(cubit.state.products, hasLength(8));
        expect(cubit.state.hasMore, isTrue);

        // The rest arrives only when loadMore is asked (scroll).
        await cubit.loadMore();
        expect(queries, hasLength(3));
        expect(queries.last.page, 1);
        expect(cubit.state.products, hasLength(16));
        await cubit.close();
      },
    );

    test('status filter reloads page zero server-side', () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([_category]));
      final queries = <ProductsQuery>[];
      when(() => repository.getProductsPage(any())).thenAnswer((invocation) {
        final query = invocation.positionalArguments.single as ProductsQuery;
        queries.add(query);
        return Future.value(
          Right(
            query.status == ProductStatusFilter.inactive
                ? _page([_summary(id: 'p2', isActive: false)], totalCount: 1)
                : _page([_summary(), _summary(id: 'p2', isActive: false)]),
          ),
        );
      });
      final cubit = buildListCubit();
      await cubit.load();
      cubit.setStatusFilter(ProductStatusFilter.inactive);
      await Future<void>.delayed(Duration.zero);
      expect(queries.last.status, ProductStatusFilter.inactive);
      expect(queries.last.page, 0);
      expect(cubit.state.products.single.id, 'p2');
      await cubit.close();
    });

    test('search waits for two characters, then debounces', () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([_category]));
      final queries = <ProductsQuery>[];
      when(() => repository.getProductsPage(any())).thenAnswer((invocation) {
        queries.add(invocation.positionalArguments.single as ProductsQuery);
        return Future.value(Right(_page([_summary()], totalCount: 1)));
      });
      final cubit = buildListCubit();
      await cubit.load();
      expect(queries, hasLength(1));

      // One character: hint state, no request even after debounce.
      cubit.setQuery('ا');
      expect(cubit.state.searchTooShort, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(queries, hasLength(1));

      // Two characters: one debounced request with the raw text
      // (normalization happens when the server query is built).
      cubit.setQuery('أي');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(queries, hasLength(1));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(queries, hasLength(2));
      expect(queries.last.searchText, 'أي');
      expect(queries.last.page, 0);

      // Dropping back below two characters clears the search.
      cubit.setQuery('ا');
      await Future<void>.delayed(Duration.zero);
      expect(queries, hasLength(3));
      expect(queries.last.searchText, '');
      await cubit.close();
    });

    test('stale page response never overwrites a newer filter', () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([_category]));
      final completers = <Completer<Either<Failure, ProductsPageResult>>>[];
      when(() => repository.getProductsPage(any())).thenAnswer((_) {
        final completer = Completer<Either<Failure, ProductsPageResult>>();
        completers.add(completer);
        return completer.future;
      });
      final cubit = buildListCubit();
      final loading = cubit.load();
      await Future<void>.delayed(Duration.zero);
      completers[0].complete(Right(_page([_summary()], totalCount: 1)));
      await loading;

      cubit.setStatusFilter(ProductStatusFilter.active);
      cubit.setStatusFilter(ProductStatusFilter.inactive);
      await Future<void>.delayed(Duration.zero);
      // Newer request answers first...
      completers[2].complete(
        Right(_page([_summary(id: 'p2', isActive: false)], totalCount: 1)),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.products.single.id, 'p2');
      // ...then the stale one lands and must be ignored.
      completers[1].complete(Right(_page([_summary()], totalCount: 1)));
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.products.single.id, 'p2');
      await cubit.close();
    });

    blocTest<ProductsCubit, ProductsState>(
      'toggleActive flips the row, counts and announces',
      build: () {
        stubFirstPage();
        when(() => repository.setProductActive('p1', false))
            .thenAnswer((_) async => const Right(null));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.toggleActive(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products.first.isActive, isFalse);
        expect(cubit.state.counts.active, 0);
        expect(cubit.state.counts.inactive, 2);
        expect(cubit.state.lastAction, ProductsAction.deactivated);
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'delete refused for a product with orders keeps the row',
      build: () {
        stubFirstPage();
        when(() => repository.deleteProduct('p1'))
            .thenAnswer((_) async => const Left(ProductHasOrdersFailure()));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.deleteProduct(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products, hasLength(2));
        expect(cubit.state.actionFailure, isA<ProductHasOrdersFailure>());
      },
    );

    blocTest<ProductsCubit, ProductsState>(
      'delete success removes the row and drops the counts',
      build: () {
        stubFirstPage();
        when(() => repository.deleteProduct('p1'))
            .thenAnswer((_) async => const Right([]));
        return buildListCubit();
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.deleteProduct(_summary());
      },
      verify: (cubit) {
        expect(cubit.state.products.single.id, 'p2');
        expect(cubit.state.counts.all, 1);
        expect(cubit.state.totalCount, 1);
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
      'create uploads picked images in order after saving',
      build: () {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const Right([_category]));
        when(() => repository.createProduct(any()))
            .thenAnswer((_) async => const Right(_product));
        when(() => repository.uploadImages(any(), any())).thenAnswer(
          (_) async => const Right([
            ProductImage(
              id: 'i1',
              productId: 'p1',
              storagePath: 'products/phone-x/a.png',
              sortOrder: 0,
              url: 'https://example.com/a.png',
            ),
          ]),
        );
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
          pendingImages: [
            PickedProductImage(
              name: 'a.png',
              extension: 'png',
              bytes: Uint8List.fromList([1, 2, 3]),
            ),
            PickedProductImage(
              name: 'b.jpg',
              extension: 'jpg',
              bytes: Uint8List.fromList([4, 5]),
            ),
          ],
        );
      },
      verify: (cubit) {
        expect(cubit.state.savedProductId, 'p1');
        expect(cubit.state.imageUploadFailedAfterCreate, isFalse);
        expect(cubit.state.details!.images, hasLength(1));
        final captured = verify(
          () => repository.uploadImages(captureAny(), captureAny()),
        ).captured;
        expect((captured[0] as AdminProduct).id, 'p1');
        expect(
          (captured[1] as List<PickedProductImage>).map((image) => image.name),
          ['a.png', 'b.jpg'],
        );
      },
    );

    blocTest<ProductEditorCubit, ProductEditorState>(
      'image upload failure after create keeps the product, no duplicate',
      build: () {
        when(() => repository.getCategories())
            .thenAnswer((_) async => const Right([_category]));
        when(() => repository.createProduct(any()))
            .thenAnswer((_) async => const Right(_product));
        when(() => repository.uploadImages(any(), any()))
            .thenAnswer((_) async => const Left(NetworkFailure()));
        when(() => repository.updateProduct(any(), any()))
            .thenAnswer((_) async => const Right(_product));
        return buildEditor(productId: null);
      },
      act: (cubit) async {
        await cubit.load();
        const draft = ProductDraft(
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
        await cubit.saveProduct(
          draft,
          pendingImages: [
            PickedProductImage(
              name: 'a.png',
              extension: 'png',
              bytes: Uint8List.fromList([1]),
            ),
          ],
        );
        expect(cubit.state.savedProductId, 'p1');
        expect(cubit.state.imageUploadFailedAfterCreate, isTrue);
        // Saving again updates the created product, never re-creates.
        await cubit.saveProduct(draft);
      },
      verify: (cubit) {
        verify(() => repository.createProduct(any())).called(1);
        verify(() => repository.updateProduct('p1', any())).called(1);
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
    registerFallbackValue(const ProductsQuery());
    registerFallbackValue(_product);
    registerFallbackValue(<PickedProductImage>[]);
  });
}
