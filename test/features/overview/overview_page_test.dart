import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_theme.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/domain/repositories/overview_repository.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/overview/presentation/pages/overview_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockOverviewRepository extends Mock implements OverviewRepository {}

void main() {
  testWidgets('overview page renders stats, chart and lists in Arabic', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _MockOverviewRepository();
    when(() => repository.getOverview()).thenAnswer(
      (_) async => Right(
        OverviewStats(
          salesToday: 1500,
          salesThisMonth: 9200,
          ordersToday: 3,
          ordersByStatus: const {
            OrderStatus.pending: 2,
            OrderStatus.delivered: 7,
          },
          dailySales: [
            for (var i = 13; i >= 0; i--)
              DailySales(
                day: DateTime(2026, 12, 17).subtract(Duration(days: i)),
                total: i == 0 ? 1500 : 0,
                ordersCount: i == 0 ? 3 : 0,
              ),
          ],
          latestOrders: [
            LatestOrder(
              id: 'a1b2c3d4e5f6',
              status: OrderStatus.pending,
              total: 750,
              placedAt: DateTime(2026, 12, 17, 12),
              customerName: 'أحمد',
            ),
          ],
          lowStockProducts: const [
            LowStockProduct(
              id: 'p1',
              nameAr: 'سماعات',
              nameEn: 'Headphones',
              stock: 2,
              price: 499,
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: BlocProvider<OverviewCubit>(
          create: (_) =>
              OverviewCubit(getOverview: GetOverview(repository))..load(),
          child: const OverviewPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('نظرة عامة'), findsOneWidget);
    expect(find.text('مبيعات النهارده'), findsOneWidget);
    expect(find.textContaining('1,500'), findsWidgets);
    expect(find.text('مبيعات آخر 14 يوم'), findsOneWidget);
    expect(find.text('أحدث الطلبات'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('مخزون قرب يخلص'), findsOneWidget);
    expect(find.text('سماعات'), findsOneWidget);
    expect(find.text('المتبقي 2'), findsOneWidget);
  });
}
