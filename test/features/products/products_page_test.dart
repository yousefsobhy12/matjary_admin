import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/repositories/products_repository.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_product_details.dart';
import 'package:matjary_admin/features/products/domain/usecases/get_products.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/products/presentation/pages/product_editor_page.dart';
import 'package:matjary_admin/features/products/presentation/pages/products_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockProductsRepository extends Mock implements ProductsRepository {}

Widget _app(Widget home) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    home: home,
  );
}

const _category = AdminCategory(
  id: 'c1',
  slug: 'electronics',
  nameAr: 'إلكترونيات',
  nameEn: 'Electronics',
  isActive: true,
  sortOrder: 0,
);

AdminProductSummary _summary({
  String id = 'p1',
  String nameAr = 'هاتف إكس',
  bool isActive = true,
  int stock = 10,
}) {
  return AdminProductSummary(
    id: id,
    categoryId: 'c1',
    slug: 'phone-x',
    nameAr: nameAr,
    nameEn: 'Phone X',
    price: 800,
    compareAtPrice: 1000,
    stock: stock,
    isFeatured: true,
    isActive: isActive,
    variantCount: 2,
  );
}

void main() {
  late _MockProductsRepository repository;

  setUp(() {
    repository = _MockProductsRepository();
  });

  testWidgets('products page lists products with indigo selected chip', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => repository.getCategories())
        .thenAnswer((_) async => const Right([_category]));
    when(() => repository.getProductsPage(any())).thenAnswer((invocation) {
      final query = invocation.positionalArguments.single as ProductsQuery;
      final inactiveOnly = query.status == ProductStatusFilter.inactive;
      return Future.value(
        Right(
          ProductsPageResult(
            products: inactiveOnly
                ? [_summary(id: 'p2', nameAr: 'منتج موقوف', isActive: false)]
                : [
                    _summary(),
                    _summary(id: 'p2', nameAr: 'منتج موقوف', isActive: false),
                  ],
            totalCount: inactiveOnly ? 1 : 2,
            page: 0,
            pageSize: ProductsQuery.defaultPageSize,
            counts: const ProductStatusCounts(active: 1, inactive: 1),
          ),
        ),
      );
    });

    await tester.pumpWidget(
      _app(
        BlocProvider<ProductsCubit>(
          create: (_) => ProductsCubit(
            getProducts: GetProducts(repository),
            repository: repository,
          )..load(),
          child: const ProductsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('هاتف إكس'), findsOneWidget);
    expect(find.text('منتج موقوف'), findsOneWidget);
    expect(find.text('مميز'), findsWidgets);
    expect(find.textContaining('20%'), findsWidgets);

    // The selected "all" chip is filled with the brand indigo.
    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    final selected = chips.where((chip) => chip.selected).toList();
    expect(selected, isNotEmpty);
    expect(selected.first.selectedColor, AppColors.light.primary);

    // Filtering to inactive hides the active product.
    await tester.tap(find.textContaining('موقوفة'));
    await tester.pumpAndSettle();
    expect(find.text('هاتف إكس'), findsNothing);
    expect(find.text('منتج موقوف'), findsOneWidget);
  });

  testWidgets('editor validates the form before saving', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => repository.getCategories())
        .thenAnswer((_) async => const Right([_category]));

    await tester.pumpWidget(
      _app(
        BlocProvider<ProductEditorCubit>(
          create: (_) => ProductEditorCubit(
            productId: null,
            getProductDetails: GetProductDetails(repository),
            repository: repository,
          )..load(),
          child: const ProductEditorPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('منتج جديد'), findsOneWidget);
    // Images can be picked right on the add page, before saving.
    expect(find.text('إضافة صور'), findsOneWidget);
    expect(find.textContaining('ستُرفع هذه الصور عند حفظ المنتج'), findsOneWidget);
    // Variants still unlock only after the first save.
    expect(find.textContaining('احفظ المنتج أولاً'), findsOneWidget);

    await tester.ensureVisible(find.text('حفظ المنتج'));
    await tester.tap(find.text('حفظ المنتج'));
    await tester.pumpAndSettle();

    expect(find.text('هذا الحقل مطلوب.'), findsWidgets);
    verifyNever(() => repository.createProduct(any()));
  });

  testWidgets('editor shows variants and images for a saved product', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => repository.getProductDetails('p1')).thenAnswer(
      (_) async => const Right(
        AdminProductDetails(
          product: AdminProduct(
            id: 'p1',
            categoryId: 'c1',
            slug: 'phone-x',
            nameAr: 'هاتف إكس',
            nameEn: 'Phone X',
            descriptionAr: 'وصف',
            descriptionEn: 'Description',
            price: 800,
            stock: 10,
            isFeatured: false,
            isActive: true,
          ),
          variants: [
            ProductVariant(
              id: 'v1',
              productId: 'p1',
              sku: 'PHONE-X-M',
              size: 'M',
              priceDelta: 50,
              stock: 3,
              isActive: true,
            ),
          ],
          images: [],
          categories: [_category],
        ),
      ),
    );

    await tester.pumpWidget(
      _app(
        BlocProvider<ProductEditorCubit>(
          create: (_) => ProductEditorCubit(
            productId: 'p1',
            getProductDetails: GetProductDetails(repository),
            repository: repository,
          )..load(),
          child: const ProductEditorPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تعديل المنتج'), findsOneWidget);
    expect(find.textContaining('PHONE-X-M'), findsOneWidget);
    expect(find.text('إضافة صور'), findsOneWidget);
    // Delete is an outlined button with a red border (S3 language).
    final deleteButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('حذف المنتج'),
        matching: find.byType(OutlinedButton),
      ),
    );
    final side = deleteButton.style?.side?.resolve({});
    expect(side?.color, AppColors.light.error);
  });

  setUpAll(() {
    registerFallbackValue(const ProductsQuery());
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
  });
}
