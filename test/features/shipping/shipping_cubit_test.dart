import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:matjary_admin/features/shipping/domain/usecases/get_shipping_rates.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_cubit.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockShippingRepository extends Mock implements ShippingRepository {}

AdminShippingRate _rate({
  String code = 'cairo',
  String nameAr = 'القاهرة',
  String nameEn = 'Cairo',
  double fee = 50,
}) {
  return AdminShippingRate(
    governorateCode: code,
    nameAr: nameAr,
    nameEn: nameEn,
    fee: fee,
    minDeliveryDays: 1,
    maxDeliveryDays: 2,
    isActive: true,
  );
}

const _draft = ShippingRateDraft(
  fee: 200,
  minDeliveryDays: 1,
  maxDeliveryDays: 2,
  isActive: true,
);

void main() {
  late _MockShippingRepository repository;

  setUp(() {
    repository = _MockShippingRepository();
    registerFallbackValue(_draft);
  });

  ShippingCubit buildCubit() => ShippingCubit(
    getShippingRates: GetShippingRates(repository),
    repository: repository,
  );

  blocTest<ShippingCubit, ShippingState>(
    'load emits the rates',
    build: () {
      when(() => repository.getShippingRates())
          .thenAnswer((_) async => Right([_rate()]));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ShippingState>().having(
        (state) => state.status,
        'status',
        ShippingStatus.loading,
      ),
      isA<ShippingState>()
          .having((state) => state.status, 'status', ShippingStatus.loaded)
          .having((state) => state.rates.length, 'rates', 1),
    ],
  );

  test('saving re-sorts cheapest first and announces', () async {
    when(() => repository.getShippingRates()).thenAnswer(
      (_) async => Right([
        _rate(),
        _rate(code: 'giza', nameAr: 'الجيزة', nameEn: 'Giza', fee: 60),
      ]),
    );
    when(() => repository.updateShippingRate('cairo', any()))
        .thenAnswer((_) async => Right(_rate(fee: 200)));
    final cubit = buildCubit();
    await cubit.load();

    final failure = await cubit.saveShippingRate(
      cubit.state.rates.first,
      _draft,
    );

    expect(failure, isNull);
    expect(cubit.state.rates.map((rate) => rate.governorateCode), [
      'giza',
      'cairo',
    ]);
    expect(cubit.state.lastSavedGovernorate, 'cairo');
    await cubit.close();
  });

  test('a failed save returns the failure to the dialog', () async {
    when(() => repository.getShippingRates())
        .thenAnswer((_) async => Right([_rate()]));
    when(() => repository.updateShippingRate('cairo', any()))
        .thenAnswer((_) async => const Left(InvalidOfferDataFailure()));
    final cubit = buildCubit();
    await cubit.load();

    final failure = await cubit.saveShippingRate(
      cubit.state.rates.single,
      _draft,
    );

    expect(failure, isA<InvalidOfferDataFailure>());
    expect(cubit.state.rates.single.fee, 50);
    expect(cubit.state.busyGovernorateCode, isNull);
    await cubit.close();
  });
}
