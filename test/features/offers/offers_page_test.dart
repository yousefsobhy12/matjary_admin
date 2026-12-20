import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/offers/domain/usecases/get_promo_codes.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/offers/presentation/pages/offers_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockOffersRepository extends Mock implements OffersRepository {}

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

AdminPromoCode _code({
  String id = 'p1',
  String code = 'WELCOME10',
  bool isActive = true,
  DateTime? expiresAt,
}) {
  return AdminPromoCode(
    id: id,
    code: code,
    discountType: DiscountType.percent,
    discountValue: 10,
    minOrderAmount: 500,
    maxDiscountAmount: 200,
    expiresAt: expiresAt,
    usedCount: 3,
    isActive: isActive,
  );
}

void main() {
  late _MockOffersRepository repository;

  setUp(() {
    repository = _MockOffersRepository();
    registerFallbackValue(
      const PromoCodeDraft(
        code: 'X',
        discountType: DiscountType.percent,
        discountValue: 1,
        minOrderAmount: 0,
        isActive: true,
      ),
    );
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        BlocProvider<OffersCubit>(
          create: (_) => OffersCubit(
            getPromoCodes: GetPromoCodes(repository),
            repository: repository,
          )..load(),
          child: const OffersPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers page lists codes with status badges and indigo chip', (
    tester,
  ) async {
    when(() => repository.getPromoCodes()).thenAnswer(
      (_) async => Right([
        _code(),
        _code(id: 'p2', code: 'OLD5', isActive: false),
        _code(
          id: 'p3',
          code: 'GONE10',
          expiresAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ]),
    );

    await pumpPage(tester);

    expect(find.text('WELCOME10'), findsOneWidget);
    expect(find.text('OLD5'), findsOneWidget);
    expect(find.text('مفعّل'), findsWidgets);
    expect(find.text('موقوف'), findsOneWidget);
    expect(find.text('منتهي'), findsOneWidget);
    expect(find.textContaining('خصم 10%'), findsWidgets);

    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    final selected = chips.where((chip) => chip.selected).toList();
    expect(selected, isNotEmpty);
    expect(selected.first.selectedColor, AppColors.light.primary);

    // Filtering to inactive hides the active codes.
    await tester.tap(find.textContaining('موقوفة'));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME10'), findsNothing);
    expect(find.text('OLD5'), findsOneWidget);
  });

  testWidgets('add dialog validates and catches duplicates inline', (
    tester,
  ) async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));

    await pumpPage(tester);
    await tester.tap(find.text('إضافة رمز خصم'));
    await tester.pumpAndSettle();

    // Empty code + empty discount: both errors show, nothing saves.
    await tester.tap(find.text('حفظ الرمز'));
    await tester.pumpAndSettle();
    expect(find.text('أدخل الرمز.'), findsOneWidget);
    verifyNever(() => repository.createPromoCode(any()));

    // Same code in lowercase is a duplicate before any round trip.
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.first, 'welcome10');
    await tester.enterText(dialogFields.at(1), '15');
    await tester.tap(find.text('حفظ الرمز'));
    await tester.pumpAndSettle();
    expect(find.textContaining('يوجد رمز بالنص نفسه'), findsOneWidget);
    verifyNever(() => repository.createPromoCode(any()));
  });

  testWidgets('delete confirm is an outlined red button', (tester) async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));

    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('WELCOME10'), findsWidgets);
    final button = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'نعم، احذفه'),
    );
    final side = button.style?.side?.resolve(<WidgetState>{});
    expect(side?.color, AppColors.light.error);
  });
}
