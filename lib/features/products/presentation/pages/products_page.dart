import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/products_state.dart';
import 'package:matjary_admin/features/products/presentation/widgets/product_widgets.dart';

/// Products list: server-side search + category/status filters,
/// lazy-loaded one page at a time with infinite scroll, newest
/// first. Search mirrors the customer app and starts at two typed
/// characters. Tapping a product opens its editor;
/// activate/deactivate and delete live on the row.
class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final _scrollController = ScrollController();

  /// Last action counter already announced, so filter/query
  /// changes (which also reach the listener for scroll reset)
  /// never re-show an old snackbar.
  int _lastAnnouncedAction = 0;

  /// Last category/status/query signature seen, to reset scroll
  /// only when the query actually changes (not on row actions).
  String _lastQuerySignature = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Genuine near-bottom scroll only: a list shorter than the
    // viewport (maxScrollExtent 0) or a retained offset after a
    // filter reset must never auto-chain page loads and fill the
    // whole category by itself.
    if (position.maxScrollExtent > 0 &&
        position.pixels > 0 &&
        position.pixels >= position.maxScrollExtent - 600) {
      context.read<ProductsCubit>().loadMore();
    }
  }

  /// Back to the top whenever the query changes, so switching
  /// category/status/search starts from the first lazy page
  /// instead of keeping a bottom offset that would immediately
  /// pull the next pages in.
  void _resetScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocConsumer<ProductsCubit, ProductsState>(
        listenWhen: (previous, current) =>
            current.actionCounter != previous.actionCounter ||
            current.categoryFilter != previous.categoryFilter ||
            current.statusFilter != previous.statusFilter ||
            current.query != previous.query,
        listener: (context, state) {
          final signature =
              '${state.categoryFilter}|${state.statusFilter}|${state.query}';
          if (signature != _lastQuerySignature) {
            _lastQuerySignature = signature;
            _resetScroll();
          }
          if (state.actionCounter == _lastAnnouncedAction) return;
          _lastAnnouncedAction = state.actionCounter;
          final messenger = ScaffoldMessenger.of(context);
          messenger.hideCurrentSnackBar();
          if (state.actionFailure != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  productsFailureMessage(l10n, state.actionFailure),
                ),
                backgroundColor: colors.error,
              ),
            );
          } else if (state.lastAction != null) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(switch (state.lastAction!) {
                  ProductsAction.activated => l10n.productActivated,
                  ProductsAction.deactivated => l10n.productDeactivated,
                  ProductsAction.deleted => l10n.productDeleted,
                  ProductsAction.deletedWithOrphanFiles =>
                    l10n.imageCleanupFailed,
                }),
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            controller: _scrollController,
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
                                l10n.products,
                                style: textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.productsSubtitle,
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
                              : () => context.read<ProductsCubit>().load(),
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
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: () =>
                              context.go('${AppRoutes.products}/new'),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addProduct),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    switch (state.status) {
                      ProductsStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      ProductsStatus.failure => _ProductsError(state: state),
                      ProductsStatus.loaded => _ProductsContent(state: state),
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

class _ProductsError extends StatelessWidget {
  const _ProductsError({required this.state});

  final ProductsState state;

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
                  ? l10n.productsLoadError
                  : productsFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<ProductsCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductsContent extends StatelessWidget {
  const _ProductsContent({required this.state});

  final ProductsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;
    final visible = state.products;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) => context.read<ProductsCubit>().setQuery(value),
          decoration: InputDecoration(
            hintText: l10n.searchProductsHint,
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
        if (state.searchTooShort) ...[
          const SizedBox(height: 8),
          Text(
            l10n.searchMinChars,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ProductFilterChip(
              label:
                  '${l10n.allProducts} '
                  '(${state.countFor(ProductStatusFilter.all)})',
              selected: state.statusFilter == ProductStatusFilter.all,
              onSelected: () => context.read<ProductsCubit>().setStatusFilter(
                ProductStatusFilter.all,
              ),
            ),
            ProductFilterChip(
              label:
                  '${l10n.activeProducts} '
                  '(${state.countFor(ProductStatusFilter.active)})',
              selected: state.statusFilter == ProductStatusFilter.active,
              onSelected: () => context.read<ProductsCubit>().setStatusFilter(
                ProductStatusFilter.active,
              ),
            ),
            ProductFilterChip(
              label:
                  '${l10n.inactiveProducts} '
                  '(${state.countFor(ProductStatusFilter.inactive)})',
              selected: state.statusFilter == ProductStatusFilter.inactive,
              onSelected: () => context.read<ProductsCubit>().setStatusFilter(
                ProductStatusFilter.inactive,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ProductFilterChip(
              label: l10n.allCategories,
              selected: state.categoryFilter == null,
              onSelected: () =>
                  context.read<ProductsCubit>().setCategoryFilter(null),
            ),
            for (final category in state.categories)
              ProductFilterChip(
                label: category.nameFor(languageCode),
                selected: state.categoryFilter == category.id,
                onSelected: () => context
                    .read<ProductsCubit>()
                    .setCategoryFilter(category.id),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty &&
            state.counts.all == 0 &&
            state.categoryFilter == null &&
            !state.searchTooShort &&
            state.query.trim().isEmpty)
          Text(
            l10n.noProductsYet,
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          )
        else if (visible.isEmpty)
          Text(
            l10n.noProductsMatch,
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
                  ProductFadeSlideIn(
                    key: ValueKey(visible[i].id),
                    index: i,
                    child: _ProductRow(
                      product: visible[i],
                      categoryName: state.categoryName(
                        visible[i].categoryId,
                        languageCode,
                      ),
                      busy: state.busyProductId == visible[i].id,
                    ),
                  ),
                ],
                Divider(height: 1, color: colors.surfaceMuted),
                _ListFooter(state: state),
              ],
            ),
          ),
      ],
    );
  }
}

/// Bottom of the lazy list: spinner while the next page loads, a
/// retry row when it failed, a load-more button as a fallback for
/// short viewports, and the end-of-list note.
class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state});

  final ProductsState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Center(
        child: switch ((
          state.isLoadingMore,
          state.loadMoreFailure,
          state.hasMore,
        )) {
          (true, _, _) => const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          (_, final failure?, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  '${l10n.loadMoreFailed} — '
                  '${productsFailureMessage(l10n, failure)}',
                  style: textTheme.bodyMedium?.copyWith(color: colors.error),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => context.read<ProductsCubit>().loadMore(),
                child: Text(l10n.retry),
              ),
            ],
          ),
          (_, _, true) => OutlinedButton.icon(
            onPressed: () => context.read<ProductsCubit>().loadMore(),
            icon: const Icon(Icons.expand_more),
            label: Text(l10n.loadMoreProducts),
          ),
          _ => Text(
            l10n.endOfProducts,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
        },
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.categoryName,
    required this.busy,
  });

  final AdminProductSummary product;
  final String? categoryName;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = Localizations.localeOf(context).languageCode;

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.nameFor(languageCode),
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          [
            ?categoryName,
            product.slug,
            if (product.variantCount > 0)
              l10n.variantsCount(product.variantCount),
          ].join(' · '),
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ProductBadge(
              label: product.isActive
                  ? l10n.productActive
                  : l10n.productInactive,
              background: product.isActive
                  ? colors.primary
                  : colors.surfaceMuted,
              foreground: product.isActive
                  ? colors.onPrimary
                  : colors.textSecondary,
            ),
            if (product.isFeatured)
              ProductBadge(
                label: l10n.featured,
                background: colors.accent,
                foreground: colors.onAccent,
              ),
            if (product.isOutOfStock)
              ProductBadge(
                label: l10n.outOfStock,
                background: colors.error,
                foreground: colors.onError,
              )
            else if (product.isLowStock)
              ProductBadge(
                label: l10n.stockLeft(product.stock),
                background: colors.accent,
                foreground: colors.onAccent,
              ),
          ],
        ),
      ],
    );

    final priceBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          formatMoney(context, product.price),
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
        if (product.compareAtPrice != null)
          Text(
            formatMoney(context, product.compareAtPrice!),
            style: textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        if (product.discountPercent != null)
          Text(
            '${l10n.discount} ${product.discountPercent}%',
            style: textTheme.bodySmall?.copyWith(
              color: colors.textAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (!product.isOutOfStock && !product.isLowStock)
          Text(
            l10n.stockLeft(product.stock),
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
      ],
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: product.isActive ? l10n.deactivate : l10n.activate,
          onPressed: busy
              ? null
              : () => context.read<ProductsCubit>().toggleActive(product),
          icon: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  product.isActive
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
        ),
        IconButton(
          tooltip: l10n.deleteProduct,
          onPressed: busy ? null : () => _confirmDelete(context),
          icon: Icon(Icons.delete_outline, color: colors.error),
        ),
      ],
    );

    return InkWell(
      onTap: () => context.go('${AppRoutes.products}/${product.id}/edit'),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 720) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductThumb(imageUrl: product.imageUrl),
                      const SizedBox(width: 14),
                      Expanded(child: identity),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: priceBlock),
                      actions,
                    ],
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ProductThumb(imageUrl: product.imageUrl),
                const SizedBox(width: 16),
                Expanded(flex: 3, child: identity),
                const SizedBox(width: 16),
                SizedBox(width: 170, child: priceBlock),
                const SizedBox(width: 8),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProductsCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteProductTitle),
        content: Text(l10n.deleteProductBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepProduct),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmDeleteProduct),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteProduct(product);
    }
  }
}
