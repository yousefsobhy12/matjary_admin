import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/orders_state.dart';
import 'package:matjary_admin/features/orders/presentation/widgets/order_widgets.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';

/// Orders list: status filter chips + search over the latest 200
/// orders (client-side, see `filterOrders`), newest first. Tapping
/// an order opens its details, where the status actions live.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocBuilder<OrdersCubit, OrdersState>(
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
                                l10n.orders,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.ordersSubtitle,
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
                              : () => context.read<OrdersCubit>().load(),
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
                      OrdersStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      OrdersStatus.failure => _OrdersError(state: state),
                      OrdersStatus.loaded => _OrdersContent(state: state),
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

class _OrdersError extends StatelessWidget {
  const _OrdersError({required this.state});

  final OrdersState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 80),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 48, color: colors.error),
            const SizedBox(height: 16),
            Text(
              state.failure == null
                  ? l10n.ordersLoadError
                  : ordersFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<OrdersCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersContent extends StatelessWidget {
  const _OrdersContent({required this.state});

  final OrdersState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final visible = state.visibleOrders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) => context.read<OrdersCubit>().setQuery(value),
          decoration: InputDecoration(
            hintText: l10n.searchOrdersHint,
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.surfaceMuted),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.surfaceMuted),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text('${l10n.allStatuses} (${state.countFor(null)})'),
              selected: state.statusFilter == null,
              onSelected: (_) =>
                  context.read<OrdersCubit>().setStatusFilter(null),
            ),
            for (final status in OrderStatus.values)
              ChoiceChip(
                label: Text(
                  '${orderStatusLabel(l10n, status)} '
                  '(${state.countFor(status)})',
                ),
                selected: state.statusFilter == status,
                onSelected: (_) =>
                    context.read<OrdersCubit>().setStatusFilter(status),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (state.orders.isEmpty)
          Text(
            l10n.noOrdersYet,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          )
        else if (visible.isEmpty)
          Text(
            l10n.noOrdersMatch,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.surfaceMuted),
            ),
            child: Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
                  _OrderRow(order: visible[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final AdminOrderSummary order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => context.go('${AppRoutes.orders}/${order.id}'),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final identity = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName ?? order.shortId,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.shortId} · '
                  '${formatOrderDate(context, order.placedAt)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            );
            final meta = Text(
              '${l10n.itemsCount(order.itemCount)} · '
              '${paymentMethodLabel(l10n, order.paymentMethod)}',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            );
            final total = Text(
              formatMoney(context, order.total),
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            );
            if (constraints.maxWidth < 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: identity),
                      OrderStatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: meta),
                      total,
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(flex: 3, child: identity),
                Expanded(flex: 2, child: meta),
                OrderStatusChip(status: order.status),
                const SizedBox(width: 16),
                SizedBox(
                  width: 130,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: total,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
