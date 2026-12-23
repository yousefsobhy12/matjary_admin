import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/router/route_guard.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:matjary_admin/features/auth/presentation/cubit/auth_state.dart';
import 'package:matjary_admin/features/overview/presentation/widgets/overview_widgets.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';
import 'package:matjary_admin/features/products/domain/product_form_validation.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_cubit.dart';
import 'package:matjary_admin/features/products/presentation/cubit/product_editor_state.dart';
import 'package:matjary_admin/features/products/presentation/widgets/product_widgets.dart';

/// Add/edit one product: form (names, descriptions, price/discount,
/// stock, category, featured/active) and images. On the add page
/// images are picked up front and upload as soon as the product is
/// saved; variants unlock after that first save. The slug is
/// generated from the English name on create and never changes
/// afterwards, so image paths stay stable.
class ProductEditorPage extends StatefulWidget {
  const ProductEditorPage({super.key});

  @override
  State<ProductEditorPage> createState() => _ProductEditorPageState();
}

class _ProductEditorPageState extends State<ProductEditorPage> {
  final _nameAr = TextEditingController();
  final _nameEn = TextEditingController();
  final _descriptionAr = TextEditingController();
  final _descriptionEn = TextEditingController();
  final _price = TextEditingController();
  final _compareAt = TextEditingController();
  final _stock = TextEditingController(text: '0');

  String? _categoryId;
  bool _isFeatured = false;
  bool _isActive = true;
  bool _initialized = false;
  bool _showErrors = false;
  String _initialSnapshot = '';

  /// Images picked on the add page, uploaded on save in order.
  final List<PickedProductImage> _pickedImages = [];

  @override
  void dispose() {
    for (final controller in [
      _nameAr,
      _nameEn,
      _descriptionAr,
      _descriptionEn,
      _price,
      _compareAt,
      _stock,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _slug {
    final existing = context.read<ProductEditorCubit>().state.details?.product;
    return existing?.slug ?? slugify(_nameEn.text);
  }

  String _snapshot() => [
    _nameAr.text,
    _nameEn.text,
    _descriptionAr.text,
    _descriptionEn.text,
    _price.text,
    _compareAt.text,
    _stock.text,
    _categoryId ?? '',
    '$_isFeatured',
    '$_isActive',
    for (final image in _pickedImages) '${image.name}:${image.bytes.length}',
  ].join('|');

  bool get _isDirty => _initialized && _snapshot() != _initialSnapshot;

  void _initializeFrom(AdminProduct? product) {
    if (_initialized) return;
    _initialized = true;
    if (product != null) {
      _nameAr.text = product.nameAr;
      _nameEn.text = product.nameEn;
      _descriptionAr.text = product.descriptionAr;
      _descriptionEn.text = product.descriptionEn;
      _price.text = _amountText(product.price);
      _compareAt.text = product.compareAtPrice == null
          ? ''
          : _amountText(product.compareAtPrice!);
      _stock.text = '${product.stock}';
      _categoryId = product.categoryId;
      _isFeatured = product.isFeatured;
      _isActive = product.isActive;
    }
    _initialSnapshot = _snapshot();
  }

  String _amountText(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  ProductFormValues get _formValues => ProductFormValues(
    nameAr: _nameAr.text,
    nameEn: _nameEn.text,
    descriptionAr: _descriptionAr.text,
    descriptionEn: _descriptionEn.text,
    categoryId: _categoryId,
    slug: _slug,
    priceText: _price.text,
    compareAtText: _compareAt.text,
    stockText: _stock.text,
  );

  Future<void> _save() async {
    final errors = validateProductForm(_formValues);
    setState(() => _showErrors = true);
    if (errors.isNotEmpty) return;
    final values = _formValues;
    await context.read<ProductEditorCubit>().saveProduct(
      pendingImages: List.of(_pickedImages),
      ProductDraft(
        categoryId: values.categoryId!,
        slug: values.slug,
        nameAr: values.nameAr.trim(),
        nameEn: values.nameEn.trim(),
        descriptionAr: values.descriptionAr.trim(),
        descriptionEn: values.descriptionEn.trim(),
        price: values.price!,
        compareAtPrice: values.compareAtPrice,
        stock: values.stock!,
        isFeatured: _isFeatured,
        isActive: _isActive,
      ),
    );
    if (mounted) {
      _initialSnapshot = _snapshot();
    }
  }

  Future<void> _pickPendingImages() async {
    if (_isDemo(context)) {
      _showDemoImageMessage(context);
      return;
    }
    final images = await _pickProductImages(context);
    if (images.isNotEmpty && mounted) {
      setState(() => _pickedImages.addAll(images));
    }
  }

  void _movePickedImage(PickedProductImage image, int direction) {
    final index = _pickedImages.indexOf(image);
    final target = index + direction;
    if (index < 0 || target < 0 || target >= _pickedImages.length) return;
    setState(() {
      _pickedImages.removeAt(index);
      _pickedImages.insert(target, image);
    });
  }

  Future<void> _leave() async {
    if (!_isDirty) {
      context.go(AppRoutes.products);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.discardChanges),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      context.go(AppRoutes.products);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: BlocConsumer<ProductEditorCubit, ProductEditorState>(
        listenWhen: (previous, current) =>
            current.actionCounter != previous.actionCounter ||
            current.deleted != previous.deleted ||
            current.savedProductId != previous.savedProductId,
        listener: (context, state) {
          final messenger = ScaffoldMessenger.of(context);
          if (state.deleted) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  state.lastAction == ProductEditorAction.deletedWithOrphanFiles
                      ? l10n.imageCleanupFailed
                      : l10n.productDeleted,
                ),
              ),
            );
            context.go(AppRoutes.products);
            return;
          }
          if (state.savedProductId != null &&
              state.lastAction == ProductEditorAction.saved) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  state.imageUploadFailedAfterCreate
                      ? state.actionFailure == null
                            ? l10n.productSavedImagesFailed
                            : '${l10n.productSavedImagesFailed} '
                                  '(${productsFailureMessage(l10n, state.actionFailure)})'
                      : l10n.productSaved,
                ),
                backgroundColor: state.imageUploadFailedAfterCreate
                    ? colors.error
                    : null,
              ),
            );
            context.go('${AppRoutes.products}/${state.savedProductId}/edit');
            return;
          }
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
                  ProductEditorAction.saved => l10n.productSaved,
                  ProductEditorAction.variantSaved => l10n.variantSaved,
                  ProductEditorAction.variantDeleted => l10n.variantDeleted,
                  ProductEditorAction.imagesUploaded => l10n.imagesUploaded,
                  ProductEditorAction.imageDeleted => l10n.imageDeleted,
                  ProductEditorAction.imageCleanupFailed =>
                    l10n.imageCleanupFailed,
                  ProductEditorAction.deleted => l10n.productDeleted,
                  ProductEditorAction.deletedWithOrphanFiles =>
                    l10n.imageCleanupFailed,
                }),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == ProductEditorStatus.loaded) {
            _initializeFrom(state.details?.product);
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: _leave,
                      icon: const Icon(Icons.arrow_back),
                      label: Text(l10n.backToProducts),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.details == null
                          ? l10n.newProduct
                          : l10n.editProduct,
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    switch (state.status) {
                      ProductEditorStatus.loading => const Padding(
                        padding: EdgeInsets.only(top: 80),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      ProductEditorStatus.failure => _EditorError(state: state),
                      ProductEditorStatus.loaded => _editorContent(
                        context,
                        state,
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

  Widget _editorContent(BuildContext context, ProductEditorState state) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final errors = _showErrors
        ? validateProductForm(_formValues)
        : const <ProductFormError>[];

    String? errorFor(List<ProductFormError> kinds, String message) =>
        kinds.any(errors.contains) ? message : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Card(
          children: [
            _twoColumns(
              context,
              _field(
                controller: _nameAr,
                label: l10n.productNameAr,
                errorText: errorFor([
                  ProductFormError.nameArRequired,
                ], l10n.requiredField),
              ),
              _field(
                controller: _nameEn,
                label: l10n.productNameEn,
                errorText: errorFor(
                  [
                    ProductFormError.nameEnRequired,
                    ProductFormError.slugRequired,
                  ],
                  errors.contains(ProductFormError.slugRequired)
                      ? l10n.slugRequired
                      : l10n.requiredField,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 16),
            _twoColumns(
              context,
              _field(
                controller: _descriptionAr,
                label: l10n.descriptionAr,
                maxLines: 3,
                errorText: errorFor([
                  ProductFormError.descriptionArRequired,
                ], l10n.requiredField),
              ),
              _field(
                controller: _descriptionEn,
                label: l10n.descriptionEn,
                maxLines: 3,
                errorText: errorFor([
                  ProductFormError.descriptionEnRequired,
                ], l10n.requiredField),
              ),
            ),
            const SizedBox(height: 16),
            _twoColumns(
              context,
              _field(
                controller: _price,
                label: l10n.price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: errorFor(
                  [
                    ProductFormError.priceInvalid,
                    ProductFormError.priceNegative,
                  ],
                  errors.contains(ProductFormError.priceNegative)
                      ? l10n.invalidPrice
                      : l10n.invalidNumber,
                ),
              ),
              _field(
                controller: _compareAt,
                label: l10n.compareAtPrice,
                helperText: l10n.compareAtPriceHint,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: errorFor(
                  [
                    ProductFormError.compareAtInvalid,
                    ProductFormError.compareAtNotGreater,
                  ],
                  errors.contains(ProductFormError.compareAtNotGreater)
                      ? l10n.compareMustBeGreater
                      : l10n.invalidNumber,
                ),
              ),
            ),
            const SizedBox(height: 16),
            _twoColumns(
              context,
              _field(
                controller: _stock,
                label: l10n.stock,
                keyboardType: TextInputType.number,
                errorText: errorFor(
                  [
                    ProductFormError.stockInvalid,
                    ProductFormError.stockNegative,
                  ],
                  errors.contains(ProductFormError.stockNegative)
                      ? l10n.stockMustBeNonNegative
                      : l10n.invalidNumber,
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: InputDecoration(
                  labelText: l10n.category,
                  errorText: errorFor([
                    ProductFormError.categoryRequired,
                  ], l10n.categoryRequired),
                ),
                items: [
                  for (final category in state.categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(
                        category.nameFor(
                          Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.slug}: ${_slug.isEmpty ? '—' : _slug}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textSecondary),
            ),
            Text(
              l10n.slugHint,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.isFeatured),
              value: _isFeatured,
              onChanged: (value) => setState(() => _isFeatured = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.isActiveProduct),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: state.isSaving ? null : _save,
                  icon: state.isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(l10n.saveProduct),
                ),
                if (state.details != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: state.isBusy
                        ? null
                        : () => _confirmDeleteProduct(context),
                    icon: Icon(Icons.delete_outline, color: colors.error),
                    label: Text(
                      l10n.deleteProduct,
                      style: TextStyle(color: colors.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.error),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (state.details == null) ...[
          _PendingImagesSection(
            images: _pickedImages,
            busy: state.isSaving,
            onPick: _pickPendingImages,
            onRemove: (image) => setState(() => _pickedImages.remove(image)),
            onMove: _movePickedImage,
          ),
          const SizedBox(height: 24),
          _Card(
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: colors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.saveFirstHint)),
                ],
              ),
            ],
          ),
        ] else ...[
          _VariantsSection(state: state),
          const SizedBox(height: 24),
          _ImagesSection(state: state),
        ],
      ],
    );
  }

  Widget _twoColumns(BuildContext context, Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          return Column(children: [first, const SizedBox(height: 16), second]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? helperText,
    String? errorText,
    int maxLines = 1,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorText: errorText,
      ),
    );
  }

  Future<void> _confirmDeleteProduct(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProductEditorCubit>();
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
      await cubit.deleteProduct();
    }
  }
}

class _EditorError extends StatelessWidget {
  const _EditorError({required this.state});

  final ProductEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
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
                  ? l10n.productDetailsLoadError
                  : productsFailureMessage(l10n, state.failure),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<ProductEditorCubit>().load(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.surfaceMuted),
      ),
      // Transparent Material so ListTiles inside paint correctly.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

class _VariantsSection extends StatelessWidget {
  const _VariantsSection({required this.state});

  final ProductEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final details = state.details!;
    final languageCode = Localizations.localeOf(context).languageCode;

    return _Card(
      children: [
        _SectionHeader(
          title: l10n.variants,
          action: OutlinedButton.icon(
            onPressed: state.isBusy
                ? null
                : () => _openVariantDialog(context, null),
            icon: const Icon(Icons.add),
            label: Text(l10n.addVariant),
          ),
        ),
        const SizedBox(height: 16),
        if (details.variants.isEmpty)
          Text(
            l10n.variantsCount(0),
            style: TextStyle(color: colors.textSecondary),
          )
        else
          for (var i = 0; i < details.variants.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colors.surfaceMuted),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                details.variants[i].labelFor(languageCode).isEmpty
                    ? details.variants[i].sku
                    : details.variants[i].labelFor(languageCode),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${details.variants[i].sku} · '
                '${formatMoney(context, details.product.price + details.variants[i].priceDelta)} · '
                '${l10n.stockLeft(details.variants[i].stock)}'
                '${details.variants[i].isActive ? '' : ' · ${l10n.productInactive}'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.edit,
                    onPressed: state.isBusy
                        ? null
                        : () =>
                              _openVariantDialog(context, details.variants[i]),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: l10n.deleteVariant,
                    onPressed: state.isBusy
                        ? null
                        : () => _confirmDeleteVariant(
                            context,
                            details.variants[i],
                          ),
                    icon: Icon(Icons.delete_outline, color: colors.error),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  Future<void> _openVariantDialog(
    BuildContext context,
    ProductVariant? variant,
  ) async {
    final cubit = context.read<ProductEditorCubit>();
    final details = cubit.state.details!;
    final draft = await showDialog<VariantDraft>(
      context: context,
      builder: (dialogContext) =>
          _VariantDialog(product: details.product, variant: variant),
    );
    if (draft != null) {
      await cubit.saveVariant(variant?.id, draft);
    }
  }

  Future<void> _confirmDeleteVariant(
    BuildContext context,
    ProductVariant variant,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProductEditorCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteVariantTitle),
        content: Text(l10n.deleteVariantBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteVariant(variant);
    }
  }
}

class _VariantDialog extends StatefulWidget {
  const _VariantDialog({required this.product, required this.variant});

  final AdminProduct product;
  final ProductVariant? variant;

  @override
  State<_VariantDialog> createState() => _VariantDialogState();
}

class _VariantDialogState extends State<_VariantDialog> {
  late final _size = TextEditingController(text: widget.variant?.size ?? '');
  late final _colorAr = TextEditingController(
    text: widget.variant?.colorAr ?? '',
  );
  late final _colorEn = TextEditingController(
    text: widget.variant?.colorEn ?? '',
  );
  late final _priceDelta = TextEditingController(
    text: widget.variant == null
        ? '0'
        : _amountText(widget.variant!.priceDelta),
  );
  late final _stock = TextEditingController(
    text: '${widget.variant?.stock ?? 0}',
  );
  late bool _isActive = widget.variant?.isActive ?? true;
  bool _showErrors = false;

  static String _amountText(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  @override
  void dispose() {
    for (final controller in [_size, _colorAr, _colorEn, _priceDelta, _stock]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _sku {
    final existing = widget.variant?.sku;
    if (existing != null) return existing;
    final suffix = Random.secure()
        .nextInt(1 << 20)
        .toRadixString(36)
        .toUpperCase();
    return generateSku(
      productSlug: widget.product.slug,
      size: _size.text,
      colorEn: _colorEn.text,
      suffix: suffix,
    );
  }

  VariantFormValues get _values => VariantFormValues(
    sku: _sku,
    size: _size.text,
    colorEn: _colorEn.text,
    priceDeltaText: _priceDelta.text,
    stockText: _stock.text,
    productPrice: widget.product.price,
  );

  void _submit() {
    final errors = validateVariantForm(_values);
    setState(() => _showErrors = true);
    if (errors.isNotEmpty) return;
    String? optional(String text) => text.trim().isEmpty ? null : text.trim();
    Navigator.of(context).pop(
      VariantDraft(
        sku: _sku,
        size: optional(_size.text),
        colorAr: optional(_colorAr.text),
        colorEn: optional(_colorEn.text),
        priceDelta: _values.priceDelta!,
        stock: _values.stock!,
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final errors = _showErrors
        ? validateVariantForm(_values)
        : const <VariantFormError>[];

    return AlertDialog(
      title: Text(widget.variant == null ? l10n.addVariant : l10n.editVariant),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _size,
                decoration: InputDecoration(
                  labelText: l10n.variantSize,
                  errorText:
                      errors.contains(VariantFormError.sizeOrColorRequired)
                      ? l10n.variantNeedsSizeOrColor
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _colorAr,
                decoration: InputDecoration(labelText: l10n.variantColorAr),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _colorEn,
                decoration: InputDecoration(labelText: l10n.variantColorEn),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _priceDelta,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.priceDelta,
                  helperText: l10n.priceDeltaHint,
                  errorText:
                      errors.contains(VariantFormError.finalPriceNegative)
                      ? l10n.variantPriceNegative
                      : errors.contains(VariantFormError.priceDeltaInvalid)
                      ? l10n.invalidNumber
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.stock,
                  errorText: errors.contains(VariantFormError.stockNegative)
                      ? l10n.stockMustBeNonNegative
                      : errors.contains(VariantFormError.stockInvalid)
                      ? l10n.invalidNumber
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.sku}: $_sku',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.textSecondary),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.variantActive),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.saveVariant)),
      ],
    );
  }
}

class _ImagesSection extends StatelessWidget {
  const _ImagesSection({required this.state});

  final ProductEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final details = state.details!;

    return _Card(
      children: [
        _SectionHeader(
          title: l10n.images,
          action: OutlinedButton.icon(
            onPressed: state.isBusy ? null : () => _pickImages(context),
            icon: state.isBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.upload_outlined),
            label: Text(l10n.addImages),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.imageHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 16),
        if (details.images.isEmpty)
          Text(l10n.images, style: TextStyle(color: colors.textSecondary))
        else
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (var i = 0; i < details.images.length; i++)
                _ImageTile(
                  image: details.images[i],
                  isPrimary: i == 0,
                  isFirst: i == 0,
                  isLast: i == details.images.length - 1,
                  busy: state.isBusy,
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickImages(BuildContext context) async {
    if (_isDemo(context)) {
      _showDemoImageMessage(context);
      return;
    }
    final cubit = context.read<ProductEditorCubit>();
    final images = await _pickProductImages(context);
    if (images.isNotEmpty) {
      await cubit.uploadImages(images);
    }
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.image,
    required this.isPrimary,
    required this.isFirst,
    required this.isLast,
    required this.busy,
  });

  final ProductImage image;
  final bool isPrimary;
  final bool isFirst;
  final bool isLast;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ProductThumb(imageUrl: image.url, size: 150),
              if (isPrimary)
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: ProductBadge(
                    label: l10n.primaryImage,
                    background: colors.primary,
                    foreground: colors.onPrimary,
                  ),
                ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: l10n.moveEarlier,
                onPressed: busy || isFirst
                    ? null
                    : () => context.read<ProductEditorCubit>().moveImage(
                        image,
                        -1,
                      ),
                icon: Icon(
                  isRtl ? Icons.arrow_forward : Icons.arrow_back,
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: l10n.moveLater,
                onPressed: busy || isLast
                    ? null
                    : () => context.read<ProductEditorCubit>().moveImage(
                        image,
                        1,
                      ),
                icon: Icon(
                  isRtl ? Icons.arrow_back : Icons.arrow_forward,
                  size: 20,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: l10n.delete,
                onPressed: busy ? null : () => _confirmDelete(context),
                icon: Icon(Icons.delete_outline, size: 20, color: colors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProductEditorCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteImageTitle),
        content: Text(l10n.deleteImageBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteImage(image);
    }
  }
}

/// Picks image files and validates type/size client-side, the same
/// rules the bucket enforces. Invalid files are skipped with one
/// clear snackbar; valid ones return in pick order.
Future<List<PickedProductImage>> _pickProductImages(
  BuildContext context,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final colors = context.colors;
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: allowedProductImageExtensions.toList(),
  );
  if (picked.isEmpty) return const [];

  final images = <PickedProductImage>[];
  ImagePickError? firstError;
  for (final file in picked) {
    final extension = (file.extension ?? '').toLowerCase();
    final bytes = await file.readAsBytes();
    final error = validatePickedImage(extension, bytes.length);
    if (error != null) {
      firstError ??= error;
      continue;
    }
    images.add(
      PickedProductImage(name: file.name, extension: extension, bytes: bytes),
    );
  }
  if (firstError != null) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (firstError) {
          ImagePickError.tooLarge => l10n.imageTooLarge,
          ImagePickError.unsupportedType => l10n.unsupportedImageType,
        }),
        backgroundColor: colors.error,
      ),
    );
  }
  return images;
}

/// Images chosen on the add page before the product exists:
/// previewed from bytes, removable and reorderable, and uploaded
/// in this order when the product is saved (first = main image).
class _PendingImagesSection extends StatelessWidget {
  const _PendingImagesSection({
    required this.images,
    required this.busy,
    required this.onPick,
    required this.onRemove,
    required this.onMove,
  });

  final List<PickedProductImage> images;
  final bool busy;
  final VoidCallback onPick;
  final ValueChanged<PickedProductImage> onRemove;
  final void Function(PickedProductImage image, int direction) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return _Card(
      children: [
        _SectionHeader(
          title: l10n.images,
          action: OutlinedButton.icon(
            onPressed: busy ? null : onPick,
            icon: const Icon(Icons.upload_outlined),
            label: Text(l10n.addImages),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.pickedImagesHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.imageHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 16),
        if (images.isEmpty)
          Text(l10n.images, style: TextStyle(color: colors.textSecondary))
        else
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (var i = 0; i < images.length; i++)
                SizedBox(
                  width: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              images[i].bytes,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 150,
                                    height: 150,
                                    color: colors.surfaceMuted,
                                    child: Icon(
                                      Icons.image_outlined,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                            ),
                          ),
                          if (i == 0)
                            PositionedDirectional(
                              top: 8,
                              start: 8,
                              child: ProductBadge(
                                label: l10n.primaryImage,
                                background: colors.primary,
                                foreground: colors.onPrimary,
                              ),
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: l10n.moveEarlier,
                            onPressed: busy || i == 0
                                ? null
                                : () => onMove(images[i], -1),
                            icon: Icon(
                              isRtl ? Icons.arrow_forward : Icons.arrow_back,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.moveLater,
                            onPressed: busy || i == images.length - 1
                                ? null
                                : () => onMove(images[i], 1),
                            icon: Icon(
                              isRtl ? Icons.arrow_back : Icons.arrow_forward,
                              size: 20,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: l10n.removePickedImage,
                            onPressed: busy ? null : () => onRemove(images[i]),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: colors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Guest demo: image picking/upload is disabled with an explanation
/// instead of opening the picker -- storage is never called.
bool _isDemo(BuildContext context) =>
    context.read<AuthCubit>().state.status == AuthStatus.demo;

void _showDemoImageMessage(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.demoImageUploadUnavailable)));
}
