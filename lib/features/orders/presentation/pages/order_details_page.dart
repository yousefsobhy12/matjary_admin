import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:matjary_admin/features/orders/presentation/cubit/order_details_state.dart';
import 'package:matjary_admin/features/orders/presentation/widgets/order_widgets.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';

/// One order in full: items, customer/address snapshot, payment and
/// totals, delivery tracking, and the status actions (next legal
/// step + cancel). Status changes go through the admin RPC and move
/// the customer's tracking in the Matjary app.
class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return Scaffold(
      body: BlocConsumer<OrderDetailsCubit, OrderDetailsState>(
        listenWhen: (previous, current) =>
            current.actionFailure != null &&
                current.actionFailure != previous.actionFailure ||
            current.lastAppliedStatus != null &&
                current.lastAppliedStatus != previous.lastAppliedStatus,
        listener: (context, state) {
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          if (state.actionFailure != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(ordersFailureMessage(l10n, state.actionFailure)),
                backgroundColor: colors.error,
              ),
            );
          } else if (state.lastAppliedStatus != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  l10n.orderStatusUpdated(
                    orderStatusLabel(l10n, state.lastAppliedStatus!),
                  ),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      // Orders are pushed from the orders list, the
                      // overview and a customer's page alike, so back
                      // returns to wherever the user came from. A
                      // deep-linked order has no stack: fall back to
                      // the orders list.
                      onPressed: () => Navigator.canPop(context)
                          ? Navigator.pop(context)
                          : context.go(AppRoutes.orders),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(
                        Navigator.canPop(context)
                            ? l10n.back
                            : l10n.backToOrders,
                      ),
                    ),
                    const SizedBox(height: 8),
                    switch (state.status) {
                      OrderDetailsStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      OrderDetailsStatus.failure => _DetailsError(state: state),
                      OrderDetailsStatus.loaded => _FadeSlideIn(
                        child: _DetailsContent(state: state),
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

  final OrderDetailsState state;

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
                  ? l10n.orderDetailsLoadError
                  : ordersFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<OrderDetailsCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({required this.state});

  final OrderDetailsState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final details = state.details!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              details.shortId,
              textDirection: TextDirection.ltr,
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
                  child: child,
                ),
              ),
              child: OrderStatusChip(
                key: ValueKey(details.status),
                status: details.status,
              ),
            ),
            Text(
              formatOrderDate(context, details.placedAt),
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          // The outgoing actions stay visible while fading; they
          // must not accept a second tap for the old status.
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: AlignmentDirectional.topStart,
            children: [
              for (final previous in previousChildren)
                IgnorePointer(child: previous),
              ?currentChild,
            ],
          ),
          child: _StatusActions(key: ValueKey(details.status), state: state),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final mainColumn = Column(
              children: [
                _ItemsCard(details: details),
                const SizedBox(height: 16),
                _CustomerCard(details: details),
              ],
            );
            final sideColumn = Column(
              children: [
                _PaymentCard(details: details),
                const SizedBox(height: 16),
                _TrackingCard(details: details),
              ],
            );
            if (constraints.maxWidth < 900) {
              return Column(
                children: [mainColumn, const SizedBox(height: 16), sideColumn],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: mainColumn),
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

/// The next legal step as the primary action, cancel (with a
/// confirmation dialog) while the order is still in the store. An
/// unpaid online order cannot be confirmed by hand: the button is
/// disabled and the note explains why.
class _StatusActions extends StatelessWidget {
  const _StatusActions({super.key, required this.state});

  final OrderDetailsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final details = state.details!;
    final next = details.status.nextStatus;
    if (next == null && !details.status.canCancel) {
      return const SizedBox.shrink();
    }

    final nextLabel = switch (next) {
      OrderStatus.confirmed => l10n.actionConfirmOrder,
      OrderStatus.preparing => l10n.actionStartPreparing,
      OrderStatus.shipped => l10n.actionShipOrder,
      OrderStatus.delivered => l10n.actionMarkDelivered,
      _ => '',
    };
    final confirmBlocked =
        next == OrderStatus.confirmed && details.isAwaitingPayment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (next != null)
              FilledButton.icon(
                onPressed: state.isUpdating || confirmBlocked
                    ? null
                    : () =>
                          context.read<OrderDetailsCubit>().updateStatus(next),
                icon: state.isUpdating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.arrow_forward),
                label: Text(nextLabel),
              ),
            if (details.status.canCancel)
              OutlinedButton.icon(
                onPressed: state.isUpdating
                    ? null
                    : () => _confirmCancel(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  minimumSize: const Size(0, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: colors.error, width: 1.5),
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.actionCancelOrder),
              ),
          ],
        ),
        if (confirmBlocked) ...[
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 20, color: colors.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.awaitingPaymentNote,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OrderDetailsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelOrderTitle),
        content: Text(l10n.cancelOrderBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepOrder),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmCancelOrder),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.updateStatus(OrderStatus.cancelled);
    }
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.details});

  final AdminOrderDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    return SectionCard(
      title: l10n.orderItems,
      child: Column(
        children: [
          for (var i = 0; i < details.items.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: details.items[i].imageUrl == null
                          ? Container(
                              color: colors.surfaceMuted,
                              child: Icon(
                                Icons.image_outlined,
                                color: colors.textSecondary,
                              ),
                            )
                          : Image.network(
                              details.items[i].imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: colors.surfaceMuted,
                                child: Icon(
                                  Icons.image_outlined,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          details.items[i].nameFor(languageCode),
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (details.items[i].variantFor(languageCode) !=
                                null)
                              details.items[i].variantFor(languageCode)!,
                            '${formatMoney(context, details.items[i].unitPrice)} '
                                '${l10n.quantityShort(details.items[i].quantity)}',
                          ].join(' · '),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatMoney(context, details.items[i].lineTotal),
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.details});

  final AdminOrderDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final address = details.address;
    final phone = address.phone ?? details.customerPhone;
    final streetLine = [
      if (address.street != null) address.street!,
      if (address.building != null) '${l10n.building} ${address.building}',
      if (address.floor != null) '${l10n.floor} ${address.floor}',
      if (address.apartment != null) '${l10n.apartment} ${address.apartment}',
    ].join(' · ');

    return SectionCard(
      title: l10n.customerAndAddress,
      child: Column(
        children: [
          if (details.customerName != null)
            DetailRow(label: l10n.customer, value: details.customerName!),
          if (address.recipientName != null &&
              address.recipientName != details.customerName)
            DetailRow(label: l10n.customer, value: address.recipientName!),
          if (phone != null)
            DetailRow(
              label: l10n.phone,
              value: phone,
              valueDirection: TextDirection.ltr,
            ),
          if (address.governorateFor(languageCode) != null)
            DetailRow(
              label: l10n.governorate,
              value: address.governorateFor(languageCode)!,
            ),
          if (address.city != null)
            DetailRow(label: l10n.city, value: address.city!),
          if (streetLine.isNotEmpty)
            DetailRow(label: l10n.street, value: streetLine),
          if (address.notes != null)
            DetailRow(label: l10n.addressNotes, value: address.notes!),
          if (details.notes != null)
            DetailRow(label: l10n.orderNotes, value: details.notes!),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.details});

  final AdminOrderDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;

    return SectionCard(
      title: l10n.paymentAndTotals,
      child: Column(
        children: [
          DetailRow(
            label: l10n.paymentMethod,
            value: paymentMethodLabel(l10n, details.paymentMethod),
          ),
          if (details.payment != null)
            DetailRow(
              label: l10n.paymentStatus,
              value:
                  '${paymentStatusLabel(l10n, details.payment!.status)} · '
                  '${formatMoney(context, details.payment!.amount)}',
            ),
          Divider(height: 24, color: colors.surfaceMuted),
          DetailRow(
            label: l10n.subtotal,
            value: formatMoney(context, details.subtotal),
          ),
          if (details.discountAmount > 0)
            DetailRow(
              label: details.promoCode == null
                  ? l10n.discount
                  : '${l10n.discount} (${details.promoCode})',
              value: '- ${formatMoney(context, details.discountAmount)}',
            ),
          DetailRow(
            label: l10n.shippingFee,
            value: formatMoney(context, details.shippingFee),
          ),
          DetailRow(
            label: l10n.total,
            value: formatMoney(context, details.total),
            emphasized: true,
          ),
        ],
      ),
    );
  }
}

class _TrackingCard extends StatelessWidget {
  const _TrackingCard({required this.details});

  final AdminOrderDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tracking = details.tracking;

    return SectionCard(
      title: l10n.deliveryTracking,
      child: tracking == null
          ? Text(
              l10n.noTrackingYet,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            )
          : Column(
              children: [
                DetailRow(
                  label: l10n.deliveryTracking,
                  value: deliveryStatusLabel(l10n, tracking.status),
                ),
                if (tracking.courierName != null)
                  DetailRow(
                    label: l10n.courier,
                    value: tracking.courierPhone == null
                        ? tracking.courierName!
                        : '${tracking.courierName} · ${tracking.courierPhone}',
                  ),
                if (tracking.estimatedDeliveryAt != null)
                  DetailRow(
                    label: l10n.estimatedDelivery,
                    value: formatOrderDate(
                      context,
                      tracking.estimatedDeliveryAt!,
                    ),
                  ),
              ],
            ),
    );
  }
}

/// One gentle fade + rise when the details first load. Honors the
/// platform reduce-motion setting; status changes afterwards are
/// animated by the switchers around the chip and the actions.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
