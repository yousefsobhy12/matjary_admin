import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockOverviewRepository extends Mock implements OverviewRepository {}

OverviewStats _stats({double salesToday = 150}) {
  return OverviewStats(
    salesToday: salesToday,
    salesThisMonth: 350,
    ordersToday: 2,
    ordersByStatus: const {OrderStatus.pending: 1},
    dailySales: [
      DailySales(
        day: DateTime(2026, 12, 17),
        total: salesToday,
        ordersCount: 2,
      ),
    ],
    latestOrders: const [],
    lowStockProducts: const [],
  );
}

void main() {
  late _MockOverviewRepository repository;

  setUp(() {
    repository = _MockOverviewRepository();
  });

  OverviewCubit buildCubit() =>
      OverviewCubit(getOverview: GetOverview(repository));

  blocTest<OverviewCubit, OverviewState>(
    'load emits loading then loaded with the stats',
    build: () {
      when(() => repository.getOverview())
          .thenAnswer((_) async => Right(_stats()));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const OverviewState(status: OverviewStatus.loading),
      OverviewState(status: OverviewStatus.loaded, stats: _stats()),
    ],
  );

  blocTest<OverviewCubit, OverviewState>(
    'first load failure emits failure with the typed failure',
    build: () {
      when(() => repository.getOverview())
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return buildCubit();
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const OverviewState(status: OverviewStatus.loading),
      const OverviewState(
        status: OverviewStatus.failure,
        failure: NetworkFailure(),
      ),
    ],
  );

  blocTest<OverviewCubit, OverviewState>(
    'a failed refresh keeps the last good numbers on screen',
    build: () {
      when(() => repository.getOverview())
          .thenAnswer((_) async => const Left(NetworkFailure()));
      return buildCubit();
    },
    seed: () => OverviewState(status: OverviewStatus.loaded, stats: _stats()),
    act: (cubit) => cubit.load(),
    expect: () => [
      OverviewState(
        status: OverviewStatus.loaded,
        stats: _stats(),
        isRefreshing: true,
      ),
      OverviewState(
        status: OverviewStatus.loaded,
        stats: _stats(),
        failure: const NetworkFailure(),
      ),
    ],
  );
}
