import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/offers/domain/usecases/get_promo_codes.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_cubit.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockOffersRepository extends Mock implements OffersRepository {}

AdminPromoCode _code({
  String id = 'p1',
  String code = 'WELCOME10',
  bool isActive = true,
  int usedCount = 3,
}) {
  return AdminPromoCode(
    id: id,
    code: code,
    discountType: DiscountType.percent,
    discountValue: 10,
    minOrderAmount: 500,
    maxDiscountAmount: 200,
    usedCount: usedCount,
    isActive: isActive,
  );
}

const _draft = PromoCodeDraft(
  code: 'NEW10',
  discountType: DiscountType.percent,
  discountValue: 10,
  minOrderAmount: 0,
  isActive: true,
);

void main() {
  late _MockOffersRepository repository;

  setUp(() {
    repository = _MockOffersRepository();
    registerFallbackValue(_draft);
  });

  OffersCubit buildCubit() => OffersCubit(
    getPromoCodes: GetPromoCodes(repository),
    repository: repository,
  );

  blocTest<OffersCubit, OffersState>(
    'load emits the codes newest first',
    build: () {
      when(() => repository.getPromoCodes()).thenAnswer(
        (_) async => Right([_code(), _code(id: 'p2', code: 'SAVE100')]),
      );
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<OffersState>().having(
        (state) => state.status,
        'status',
        OffersStatus.loading,
      ),
      isA<OffersState>()
          .having((state) => state.status, 'status', OffersStatus.loaded)
          .having((state) => state.codes.length, 'codes', 2),
    ],
  );

  test('search and status filter run client-side', () async {
    when(() => repository.getPromoCodes()).thenAnswer(
      (_) async =>
          Right([_code(), _code(id: 'p2', code: 'SAVE100', isActive: false)]),
    );
    final cubit = buildCubit();
    await cubit.load();

    cubit.setQuery('welcome');
    expect(cubit.state.visibleCodes.map((code) => code.code), ['WELCOME10']);

    cubit.setQuery('');
    cubit.setStatusFilter(PromoStatusFilter.inactive);
    expect(cubit.state.visibleCodes.map((code) => code.code), ['SAVE100']);
    expect(cubit.state.countFor(PromoStatusFilter.all), 2);
    expect(cubit.state.countFor(PromoStatusFilter.active), 1);
    await cubit.close();
  });

  test('creating a code prepends it and announces', () async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));
    when(() => repository.createPromoCode(any()))
        .thenAnswer((_) async => Right(_code(id: 'p9', code: 'NEW10')));
    final cubit = buildCubit();
    await cubit.load();

    final failure = await cubit.savePromoCode(null, _draft);

    expect(failure, isNull);
    expect(cubit.state.codes.first.code, 'NEW10');
    expect(cubit.state.lastAction, OffersAction.created);
    await cubit.close();
  });

  test('a duplicate save returns the failure to the dialog', () async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));
    when(() => repository.createPromoCode(any()))
        .thenAnswer((_) async => const Left(DuplicatePromoCodeFailure()));
    final cubit = buildCubit();
    await cubit.load();

    final failure = await cubit.savePromoCode(null, _draft);

    expect(failure, isA<DuplicatePromoCodeFailure>());
    expect(cubit.state.codes.length, 1);
    expect(cubit.state.busyCodeId, isNull);
    await cubit.close();
  });

  test('toggling updates the row in place', () async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));
    when(() => repository.setPromoCodeActive('p1', false))
        .thenAnswer((_) async => const Right(null));
    final cubit = buildCubit();
    await cubit.load();

    await cubit.toggleActive(cubit.state.codes.single);

    expect(cubit.state.codes.single.isActive, isFalse);
    expect(cubit.state.lastAction, OffersAction.deactivated);
    await cubit.close();
  });

  test('deleting a used code keeps it and surfaces the refusal', () async {
    when(() => repository.getPromoCodes())
        .thenAnswer((_) async => Right([_code()]));
    when(() => repository.deletePromoCode('p1'))
        .thenAnswer((_) async => const Left(PromoHasOrdersFailure()));
    final cubit = buildCubit();
    await cubit.load();

    await cubit.deletePromoCode(cubit.state.codes.single);

    expect(cubit.state.codes.length, 1);
    expect(cubit.state.actionFailure, isA<PromoHasOrdersFailure>());
    await cubit.close();
  });
}
