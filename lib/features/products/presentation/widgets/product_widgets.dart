import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/core/l10n/gen/app_localizations.dart';
import 'package:matjary_admin/core/theme/app_colors.dart';

/// Localized message for a products failure; raw SQL never reaches
/// the UI.
String productsFailureMessage(AppLocalizations l10n, Failure? failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    NotConfiguredFailure() => l10n.notConfiguredError,
    NotAdminFailure() => l10n.notAdminError,
    ProductHasOrdersFailure() => l10n.productHasOrdersError,
    ProductNotFoundFailure() => l10n.productNotFound,
    DuplicateValueFailure() => l10n.duplicateValueError,
    InvalidProductDataFailure() => l10n.invalidProductDataError,
    DemoImageUploadFailure() => l10n.demoImageUploadUnavailable,
    ImageStorageFailure(:final detail) =>
      detail == null || detail.isEmpty
          ? l10n.genericError
          : l10n.imageUploadFailed(detail),
    // Show the underlying detail (truncated) instead of a bare
    // generic message: hiding it cost two diagnosis rounds in S4.
    // Details are exception/PostgREST text, never tokens.
    UnexpectedFailure(:final message) =>
      message == null || message.isEmpty
          ? l10n.genericError
          : l10n.unexpectedErrorDetail(
              message.length > 220 ? '${message.substring(0, 220)}…' : message,
            ),
    _ => l10n.genericError,
  };
}

/// Filter chip with the S3 look: selected is filled indigo with an
/// on-primary label, animating between states.
class ProductFilterChip extends StatelessWidget {
  const ProductFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ChoiceChip(
      label: AnimatedDefaultTextStyle(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        // Inherit the theme font (family + size) instead of a bare
        // TextStyle, so Arabic labels keep the app font everywhere.
        style: Theme.of(context).textTheme.labelLarge!.copyWith(
          color: selected ? colors.onPrimary : colors.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
        child: Text(label),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: colors.primary,
      checkmarkColor: colors.onPrimary,
      backgroundColor: colors.surface,
      side: BorderSide(color: selected ? colors.primary : colors.surfaceMuted),
    );
  }
}

/// Small status pill (active/inactive/featured/main image).
class ProductBadge extends StatelessWidget {
  const ProductBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: foreground.withValues(alpha: 0.40)),
        boxShadow: Theme.of(context).brightness == Brightness.dark
            ? [
                BoxShadow(
                  color: foreground.withValues(alpha: 0.30),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Gentle staggered entrance, same as the orders list: fade + a
/// short rise over the first rows, honoring reduce-motion.
class ProductFadeSlideIn extends StatefulWidget {
  const ProductFadeSlideIn({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<ProductFadeSlideIn> createState() => _ProductFadeSlideInState();
}

class _ProductFadeSlideInState extends State<ProductFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delay;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final stagger = widget.index > 8 ? 8 : widget.index;
    _delay ??= Timer(Duration(milliseconds: stagger * 45), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: widget.child,
      ),
    );
  }
}

/// Product thumbnail with a calm placeholder for missing/broken
/// images.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.imageUrl, this.size = 56});

  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.image_outlined,
        color: colors.textSecondary,
        size: size * 0.45,
      ),
    );
    if (imageUrl == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
      ),
    );
  }
}
