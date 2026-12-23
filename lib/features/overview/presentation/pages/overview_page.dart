import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_cubit.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_state.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';

/// The dashboard home: today's and this month's sales, orders by
/// status, the latest orders, low-stock products, and a 14-day sales
/// chart, all from the live Matjary tables.
class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocBuilder<OverviewCubit, OverviewState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.overview,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.overviewSubtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.refresh,
                          onPressed: state.isRefreshing
                              ? null
                              : () => context.read<OverviewCubit>().load(),
                          icon: state.isRefreshing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    switch (state.status) {
                      OverviewStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      OverviewStatus.failure => _OverviewError(
                        failure: state.failure,
                      ),
                      OverviewStatus.loaded => _OverviewContent(
                        stats: state.stats!,
                      ),
                    },
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OverviewError extends StatelessWidget {
  const _OverviewError({required this.failure});

  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final message = switch (failure) {
      NetworkFailure() => l10n.networkError,
      NotConfiguredFailure() => l10n.notConfiguredError,
      // Keep the detail (truncated), like every other section:
      // hiding it cost two diagnosis rounds in S4.
      UnexpectedFailure(:final message)
          when message != null && message.isNotEmpty =>
        l10n.unexpectedErrorDetail(
          message.length > 220 ? '${message.substring(0, 220)}…' : message,
        ),
      _ => l10n.overviewLoadError,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<OverviewCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({required this.stats});

  final OverviewStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 4
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            final cardWidth =
                (constraints.maxWidth - 16 * (columns - 1)) / columns;
            final cards = [
              StatCard(
                icon: Icons.today_outlined,
                label: l10n.salesToday,
                value: formatMoney(context, stats.salesToday),
              ),
              StatCard(
                icon: Icons.calendar_month_outlined,
                label: l10n.salesThisMonth,
                value: formatMoney(context, stats.salesThisMonth),
              ),
              StatCard(
                icon: Icons.receipt_long_outlined,
                label: l10n.ordersToday,
                value: '${stats.ordersToday}',
              ),
              StatCard(
                icon: Icons.hourglass_top_outlined,
                label: l10n.pendingOrders,
                value: '${stats.pendingOrders}',
                highlight: stats.pendingOrders > 0,
              ),
            ];
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final card in cards)
                  SizedBox(width: cardWidth, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: l10n.salesLast14Days,
          child: SalesChart(dailySales: stats.dailySales),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final latestOrders = SectionCard(
              title: l10n.latestOrders,
              child: LatestOrdersList(
                orders: stats.latestOrders,
                onTap: (order) =>
                    context.push('${AppRoutes.orders}/${order.id}'),
              ),
            );
            final sideColumn = Column(
              children: [
                SectionCard(
                  title: l10n.ordersByStatus,
                  child: StatusBreakdown(stats: stats),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: l10n.lowStock,
                  subtitle: l10n.lowStockHint,
                  child: LowStockList(products: stats.lowStockProducts),
                ),
              ],
            );
            if (constraints.maxWidth < 900) {
              return Column(
                children: [
                  latestOrders,
                  const SizedBox(height: 16),
                  sideColumn,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: latestOrders),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: sideColumn),
              ],
            );
          },
        ),
      ],
    );
  }
}
