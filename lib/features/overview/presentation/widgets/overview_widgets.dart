import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

/// Western digits with thousands separators, as in the Matjary app,
/// followed by the localized currency label.
String formatMoney(BuildContext context, double amount) {
  final formatted = NumberFormat('#,##0.##', 'en_US').format(amount);
  return '$formatted ${AppLocalizations.of(context).currencyEgp}';
}

String orderStatusLabel(AppLocalizations l10n, OrderStatus status) {
  return switch (status) {
    OrderStatus.pending => l10n.statusPending,
    OrderStatus.confirmed => l10n.statusConfirmed,
    OrderStatus.preparing => l10n.statusPreparing,
    OrderStatus.shipped => l10n.statusShipped,
    OrderStatus.delivered => l10n.statusDelivered,
    OrderStatus.cancelled => l10n.statusCancelled,
  };
}

Color orderStatusColor(BuildContext context, OrderStatus status) {
  final colors = context.colors;
  return switch (status) {
    OrderStatus.pending => colors.accent,
    OrderStatus.confirmed => colors.primary,
    OrderStatus.preparing => const Color(0xFF2E7FC2),
    OrderStatus.shipped => const Color(0xFF0E9594),
    OrderStatus.delivered => const Color(0xFF2E9E5B),
    OrderStatus.cancelled => colors.error,
  };
}

/// Rounded surface card with a section title, shared by every block on
/// the overview page.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// One headline number (sales today, orders today, ...).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Draws attention (e.g. orders waiting for confirmation).
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? colors.accent : colors.surfaceMuted,
          width: highlight ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: highlight ? colors.accent : colors.textAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar chart of the last 14 days. Hand-drawn with plain widgets so the
/// dashboard needs no chart dependency; time runs left to right in both
/// languages, the usual dashboard convention.
class SalesChart extends StatelessWidget {
  const SalesChart({super.key, required this.dailySales});

  final List<DailySales> dailySales;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;
    final maxTotal = dailySales.fold(
      0.0,
      (max, day) => math.max(max, day.total),
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final day in dailySales)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (day.total > 0)
                        Text(
                          NumberFormat.compact(locale: 'en_US')
                              .format(day.total),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Tooltip(
                        message:
                            '${DateFormat.MMMd(locale).format(day.day)} · '
                            '${formatMoney(context, day.total)}',
                        child: Container(
                          height: maxTotal == 0
                              ? 4
                              : math.max(4, 120 * day.total / maxTotal),
                          decoration: BoxDecoration(
                            color: day.total == 0
                                ? colors.surfaceMuted
                                : colors.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${day.day.day}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Order counts per status with proportional bars.
class StatusBreakdown extends StatelessWidget {
  const StatusBreakdown({super.key, required this.stats});

  final OverviewStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final maxCount = stats.ordersByStatus.values.fold(0, math.max);

    return Column(
      children: [
        for (final status in OrderStatus.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 130,
                  child: Text(
                    orderStatusLabel(l10n, status),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: maxCount == 0
                          ? 0
                          : (stats.ordersByStatus[status] ?? 0) / maxCount,
                      minHeight: 10,
                      backgroundColor: colors.surfaceMuted,
                      valueColor: AlwaysStoppedAnimation(
                        orderStatusColor(context, status),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${stats.ordersByStatus[status] ?? 0}',
                    textAlign: TextAlign.end,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The most recent orders; tapping one opens its details page.
class LatestOrdersList extends StatelessWidget {
  const LatestOrdersList({
    super.key,
    required this.orders,
    required this.onTap,
  });

  final List<LatestOrder> orders;

  /// Called with the tapped order (opens its details page).
  final ValueChanged<LatestOrder> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).languageCode;

    if (orders.isEmpty) {
      return Text(
        l10n.noOrdersYet,
        style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < orders.length; i++) ...[
          if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
          InkWell(
            onTap: () => onTap(orders[i]),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orders[i].customerName ?? orders[i].shortId,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${orders[i].shortId} · '
                          '${DateFormat.MMMd(locale).add_jm().format(orders[i].placedAt)}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(status: orders[i].status),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: Text(
                      formatMoney(context, orders[i].total),
                      textAlign: TextAlign.end,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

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

/// Active products at or below the low-stock threshold, emptiest first.
class LowStockList extends StatelessWidget {
  const LowStockList({super.key, required this.products});

  final List<LowStockProduct> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    if (products.isEmpty) {
      return Row(
        children: [
          Icon(Icons.check_circle_outline, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.stockHealthy,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < products.length; i++) ...[
          if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(
                  products[i].stock == 0
                      ? Icons.remove_shopping_cart_outlined
                      : Icons.inventory_2_outlined,
                  size: 20,
                  color: products[i].stock == 0 ? colors.error : colors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    products[i].nameFor(languageCode),
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  products[i].stock == 0
                      ? l10n.outOfStock
                      : l10n.stockLeft(products[i].stock),
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: products[i].stock == 0
                        ? colors.error
                        : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
