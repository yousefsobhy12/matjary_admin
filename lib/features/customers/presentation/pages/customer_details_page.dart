import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/customers/domain/entities/admin_customer.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_cubit.dart';
import 'package:matjary_admin/features/customers/presentation/cubit/customer_details_state.dart';
import 'package:matjary_admin/features/customers/presentation/widgets/customer_widgets.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/presentation/widgets/order_widgets.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';
import 'package:matjary_admin/features/products/presentation/widgets/product_widgets.dart';

/// One customer in full (read-only): profile, saved addresses and
/// orders. Each order row opens the existing order details page,
/// where the status actions live.
class CustomerDetailsPage extends StatelessWidget {
  const CustomerDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: BlocBuilder<CustomerDetailsCubit, CustomerDetailsState>(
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
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () => Navigator.canPop(context)
                                  ? Navigator.pop(context)
                                  : context.go(AppRoutes.customers),
                              icon: const Icon(Icons.arrow_back),
                              label: Text(l10n.backToCustomers),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.refresh,
                          onPressed: state.isRefreshing
                              ? null
                              : () =>
                                    context.read<CustomerDetailsCubit>().load(),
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
                    const SizedBox(height: 8),
                    switch (state.status) {
                      CustomerDetailsStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      CustomerDetailsStatus.failure => _DetailsError(
                        state: state,
                      ),
                      CustomerDetailsStatus.loaded => ProductFadeSlideIn(
                        index: 0,
                        child: _DetailsContent(details: state.details!),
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

class _DetailsError extends StatelessWidget {
  const _DetailsError({required this.state});

  final CustomerDetailsState state;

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
                  ? l10n.customerDetailsLoadError
                  : customersFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<CustomerDetailsCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.details});

  final AdminCustomerDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final customer = details.customer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomerAvatar(customer: customer, radius: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customerDisplayName(l10n, customer),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  CustomerPhoneText(
                    customer: customer,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final cards = [
              StatCard(
                icon: Icons.calendar_month_outlined,
                label: l10n.registeredAt,
                value: formatCustomerDate(context, customer.registeredAt),
              ),
              StatCard(
                icon: Icons.receipt_long_outlined,
                label: l10n.orders,
                value: '${customer.orderCount}',
              ),
              StatCard(
                icon: Icons.payments_outlined,
                label: l10n.totalSpend,
                value: formatMoney(context, customer.totalSpend),
              ),
              StatCard(
                icon: Icons.history_outlined,
                label: l10n.lastOrder,
                value: customer.lastOrderAt == null
                    ? l10n.dateNotSet
                    : formatCustomerDate(context, customer.lastOrderAt!),
              ),
            ];
            final columns = constraints.maxWidth >= 1000
                ? 4
                : constraints.maxWidth >= 560
                ? 2
                : 1;
            final cardWidth =
                (constraints.maxWidth - 16 * (columns - 1)) / columns;
            // Intrinsic card height, like the overview stat cards:
            // a fixed grid aspect ratio clipped Arabic date/spend
            // values in narrow windows (and under text scaling).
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
        const SizedBox(height: 8),
        Text(
          l10n.totalSpendHint,
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: l10n.customerAddresses,
          child: details.addresses.isEmpty
              ? Text(
                  l10n.noCustomerAddresses,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < details.addresses.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      _AddressBlock(address: details.addresses[i]),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: l10n.customerOrders,
          child: details.orders.isEmpty
              ? Text(
                  l10n.noCustomerOrders,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < details.orders.length; i++) ...[
                      if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
                      _CustomerOrderRow(order: details.orders[i]),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _AddressBlock extends StatelessWidget {
  const _AddressBlock({required this.address});

  final CustomerAddress address;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    final placeParts = <String>[
      address.governorateFor(languageCode),
      if (address.city.isNotEmpty) address.city,
      if (address.street.isNotEmpty) address.street,
      if (address.building != null) '${l10n.building} ${address.building}',
      if (address.floor != null) '${l10n.floor} ${address.floor}',
      if (address.apartment != null) '${l10n.apartment} ${address.apartment}',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  address.label ?? address.recipientName,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 10),
                ProductBadge(
                  label: l10n.defaultAddress,
                  background: colors.primary,
                  foreground: colors.onPrimary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            address.recipientName,
            style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
          ),
          Text(
            address.phone,
            textDirection: TextDirection.ltr,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            placeParts.join(' · '),
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          if (address.notes != null) ...[
            const SizedBox(height: 4),
            Text(
              '${l10n.addressNotes}: ${address.notes}',
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomerOrderRow extends StatelessWidget {
  const _CustomerOrderRow({required this.order});

  final AdminOrderSummary order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              order.shortId,
              textDirection: TextDirection.ltr,
              style: textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(width: 10),
            OrderStatusChip(status: order.status),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${formatOrderDate(context, order.placedAt)} · '
          '${paymentMethodLabel(l10n, order.paymentMethod)} · '
          '${l10n.itemsCount(order.itemCount)}',
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
      ],
    );

    final total = Text(
      formatMoney(context, order.total),
      style: textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: colors.textPrimary,
      ),
    );

    return InkWell(
      onTap: () => context.push('${AppRoutes.orders}/${order.id}'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final chevron = Icon(
              Icons.chevron_right,
              color: colors.textSecondary,
              textDirection: Directionality.of(context),
            );
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: identity),
                      chevron,
                    ],
                  ),
                  const SizedBox(height: 8),
                  total,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: identity),
                const SizedBox(width: 16),
                total,
                const SizedBox(width: 8),
                chevron,
              ],
            );
          },
        ),
      ),
    );
  }
}
