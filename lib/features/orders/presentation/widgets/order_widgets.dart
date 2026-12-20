import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/orders/domain/entities/admin_order.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';

String paymentMethodLabel(AppLocalizations l10n, OrderPaymentMethod method) {
  return switch (method) {
    OrderPaymentMethod.cashOnDelivery => l10n.paymentCashOnDelivery,
    OrderPaymentMethod.card => l10n.paymentCard,
    OrderPaymentMethod.wallet => l10n.paymentWallet,
  };
}

String paymentStatusLabel(AppLocalizations l10n, OrderPaymentStatus status) {
  return switch (status) {
    OrderPaymentStatus.pending => l10n.paymentPending,
    OrderPaymentStatus.paid => l10n.paymentPaid,
    OrderPaymentStatus.failed => l10n.paymentFailed,
    OrderPaymentStatus.refunded => l10n.paymentRefunded,
    OrderPaymentStatus.cancelled => l10n.paymentCancelled,
  };
}

String deliveryStatusLabel(AppLocalizations l10n, DeliveryStatus status) {
  return switch (status) {
    DeliveryStatus.pending => l10n.trackingPending,
    DeliveryStatus.preparing => l10n.trackingPreparing,
    DeliveryStatus.onTheWay => l10n.trackingOnTheWay,
    DeliveryStatus.delivered => l10n.trackingDelivered,
    DeliveryStatus.cancelled => l10n.trackingCancelled,
  };
}

/// Localized message for an orders failure; unexpected failures
/// keep their detail (truncated) so a screenshot is diagnosable
/// as-is, like every other section.
String ordersFailureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    NotConfiguredFailure() => l10n.notConfiguredError,
    NotAdminFailure() => l10n.notAdminError,
    InvalidOrderTransitionFailure() => l10n.invalidTransitionError,
    OrderNotPaidFailure() => l10n.orderNotPaidError,
    OrderNotFoundFailure() => l10n.orderNotFound,
    UnexpectedFailure(:final message) =>
      message == null || message.isEmpty
          ? l10n.genericError
          : l10n.unexpectedErrorDetail(
              message.length > 220 ? '${message.substring(0, 220)}…' : message,
            ),
    _ => l10n.genericError,
  };
}

String formatOrderDate(BuildContext context, DateTime dateTime) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(locale).add_jm().format(dateTime);
}

/// Colored status pill, same colors as the overview breakdown.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = orderStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        orderStatusLabel(l10n, status),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Label/value row used across the details sections. The value sits
/// at the card edge (end), so totals line up in both directions.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
    this.valueDirection,
  });

  final String label;
  final String value;
  final bool emphasized;
  final TextDirection? valueDirection;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                fontWeight: emphasized ? FontWeight.w700 : null,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              textDirection: valueDirection,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
