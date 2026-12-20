import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:matjary_admin/features/shipping/domain/usecases/get_shipping_rates.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:matjary_admin/features/shipping/presentation/pages/shipping_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockShippingRepository extends Mock implements ShippingRepository {}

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

AdminShippingRate _rate({
  String code = 'cairo',
  String nameAr = 'القاهرة',
  String nameEn = 'Cairo',
  double fee = 50,
  bool isActive = true,
}) {
  return AdminShippingRate(
    governorateCode: code,
    nameAr: nameAr,
    nameEn: nameEn,
    fee: fee,
    minDeliveryDays: 1,
    maxDeliveryDays: 2,
    isActive: isActive,
  );
}

void main() {
  late _MockShippingRepository repository;

  setUp(() {
    repository = _MockShippingRepository();
    registerFallbackValue(
      const ShippingRateDraft(
        fee: 1,
        minDeliveryDays: 1,
        maxDeliveryDays: 2,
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
        BlocProvider<ShippingCubit>(
          create: (_) => ShippingCubit(
            getShippingRates: GetShippingRates(repository),
            repository: repository,
          )..load(),
          child: const ShippingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shipping page lists governorates and searches by name', (
    tester,
  ) async {
    when(() => repository.getShippingRates()).thenAnswer(
      (_) async => Right([
        _rate(),
        _rate(code: 'giza', nameAr: 'الجيزة', nameEn: 'Giza'),
        _rate(
          code: 'new-valley',
          nameAr: 'الوادي الجديد',
          nameEn: 'New Valley',
          fee: 140,
          isActive: false,
        ),
      ]),
    );

    await pumpPage(tester);

    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('الجيزة'), findsOneWidget);
    expect(find.textContaining('140'), findsOneWidget);
    // The inactive governorate is badged, not hidden.
    expect(find.text('موقوف'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'giza');
    await tester.pumpAndSettle();
    expect(find.text('القاهرة'), findsNothing);
    expect(find.text('الجيزة'), findsOneWidget);
  });

  testWidgets('edit dialog warns on deactivate and saves the new fee', (
    tester,
  ) async {
    when(() => repository.getShippingRates())
        .thenAnswer((_) async => Right([_rate()]));
    when(() => repository.updateShippingRate('cairo', any()))
        .thenAnswer((_) async => Right(_rate(fee: 75, isActive: false)));

    await pumpPage(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('تعديل سعر الشحن'), findsOneWidget);

    // Turning delivery off shows the plain warning.
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('لن يتمكن العملاء من إنشاء طلبات إلى هذه المحافظة'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, '75');
    await tester.tap(find.text('حفظ السعر'));
    await tester.pumpAndSettle();

    verify(() => repository.updateShippingRate('cairo', any())).called(1);
    expect(find.textContaining('75'), findsWidgets);
    expect(find.textContaining('تم حفظ شحن القاهرة'), findsOneWidget);
  });
}
