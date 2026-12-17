import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/products/domain/entities/admin_product.dart';

enum ProductEditorStatus { loading, loaded, failure }

/// One-off outcomes the editor page announces with a snackbar.
enum ProductEditorAction {
  saved,
  variantSaved,
  variantDeleted,
  imagesUploaded,
  imageDeleted,
  deleted,
  deletedWithOrphanFiles,
  imageCleanupFailed,
}

class ProductEditorState extends Equatable {
  const ProductEditorState({
    this.status = ProductEditorStatus.loading,
    this.categories = const [],
    this.details,
    this.failure,
    this.actionFailure,
    this.lastAction,
    this.actionCounter = 0,
    this.isSaving = false,
    this.isBusy = false,
    this.savedProductId,
    this.deleted = false,
  });

  final ProductEditorStatus status;

  /// All categories (for the dropdown), loaded for both new and
  /// existing products.
  final List<AdminCategory> categories;

  /// Null while creating a new product that has not been saved yet.
  final AdminProductDetails? details;
  final Failure? failure;
  final Failure? actionFailure;
  final ProductEditorAction? lastAction;
  final int actionCounter;

  /// Product form save in flight.
  final bool isSaving;

  /// Variant/image/delete operation in flight.
  final bool isBusy;

  /// Set after a successful create so the page can move to the
  /// edit route (where variants/images unlock).
  final String? savedProductId;

  /// Set after a successful delete so the page returns to the list.
  final bool deleted;

  bool get isNew => details == null;

  ProductEditorState copyWith({
    ProductEditorStatus? status,
    List<AdminCategory>? categories,
    AdminProductDetails? details,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    ProductEditorAction? lastAction,
    bool clearLastAction = false,
    int? actionCounter,
    bool? isSaving,
    bool? isBusy,
    String? savedProductId,
    bool? deleted,
  }) {
    return ProductEditorState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      details: details ?? this.details,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      lastAction: clearLastAction ? null : (lastAction ?? this.lastAction),
      actionCounter: actionCounter ?? this.actionCounter,
      isSaving: isSaving ?? this.isSaving,
      isBusy: isBusy ?? this.isBusy,
      savedProductId: savedProductId ?? this.savedProductId,
      deleted: deleted ?? this.deleted,
    );
  }

  @override
  List<Object?> get props => [
    status,
    categories,
    details,
    failure,
    actionFailure,
    lastAction,
    actionCounter,
    isSaving,
    isBusy,
    savedProductId,
    deleted,
  ];
}
